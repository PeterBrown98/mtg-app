import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'user_tables.dart';

export 'user_tables.dart';

part 'user_database.g.dart';

/// Dati dell'utente (liste, collezione, mazzi). Mai toccato dagli aggiornamenti del catalogo.
@DriftDatabase(tables: [Lists, ListItems, Decks, DeckCards])
class UserDatabase extends _$UserDatabase {
  UserDatabase(super.executor);

  factory UserDatabase.open(File file) =>
      UserDatabase(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedSystemLists();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Liste di sistema: il nome mostrato è localizzato in base a [ListKind].
  Future<void> _seedSystemLists() async {
    const system = [
      (ListKind.collection, 'Collection'),
      (ListKind.wishlist, 'Wishlist'),
      (ListKind.trade, 'Trade'),
    ];
    await batch((b) {
      for (final (i, (kind, name)) in system.indexed) {
        b.insert(lists, ListsCompanion.insert(name: name, kind: kind, sortOrder: Value(i)));
      }
    });
  }

  Stream<List<UserList>> watchLists() =>
      (select(lists)..orderBy([(l) => OrderingTerm(expression: l.sortOrder)])).watch();

  Future<int> _systemListId(ListKind kind) async =>
      (await (select(lists)..where((l) => l.kind.equalsValue(kind))..limit(1)).getSingle()).id;

  /// Aggiunge una copia di [card] alla lista di sistema [kind] (incrementa se già presente
  /// con stessa finitura, condizione e lingua).
  Future<void> addOneToSystemList(
    ListKind kind,
    CardRef card, {
    CardFinish finish = CardFinish.nonfoil,
  }) async =>
      addOneToList(await _systemListId(kind), card, finish: finish);

  /// Aggiunge una copia di [card] alla lista [listId] (incrementa se già presente).
  Future<void> addOneToList(int listId, CardRef card, {CardFinish finish = CardFinish.nonfoil}) async {
    await into(listItems).insert(
      ListItemsCompanion.insert(
        listId: listId,
        scryfallUuid: card.scryfallUuid,
        oracleUuid: card.oracleUuid,
        setCode: card.setCode,
        collectorNumber: card.collectorNumber,
        finish: Value(finish),
      ),
      onConflict: DoUpdate(
        (old) => ListItemsCompanion.custom(
          quantity: old.quantity + const Constant(1),
          updatedAt: currentDateAndTime,
        ),
        target: [
          listItems.listId,
          listItems.scryfallUuid,
          listItems.finish,
          listItems.condition,
          listItems.language,
        ],
      ),
    );
  }

  /// Crea una lista personalizzata in fondo all'elenco.
  Future<int> createList(String name) async {
    final maxOrder = lists.sortOrder.max();
    final last = await (selectOnly(lists)..addColumns([maxOrder])).map((r) => r.read(maxOrder)).getSingle();
    return into(lists).insert(
      ListsCompanion.insert(name: name.trim(), kind: ListKind.custom, sortOrder: Value((last ?? 0) + 1)),
    );
  }

  /// Mazzi, dal modificato più di recente.
  Stream<List<Deck>> watchDecks() =>
      (select(decks)..orderBy([(d) => OrderingTerm.desc(d.updatedAt)])).watch();

  Future<int> createDeck(String name, String format) =>
      into(decks).insert(DecksCompanion.insert(name: name.trim(), format: format));

  /// Aggiunge [quantity] copie di [card] al mazzo (incrementa se già presente nello stesso board).
  Future<void> addCardToDeck(
    int deckId,
    CardRef card, {
    DeckBoard board = DeckBoard.main,
    CardFinish finish = CardFinish.nonfoil,
    int quantity = 1,
  }) =>
      transaction(() async {
        await into(deckCards).insert(
          DeckCardsCompanion.insert(
            deckId: deckId,
            scryfallUuid: card.scryfallUuid,
            oracleUuid: card.oracleUuid,
            setCode: card.setCode,
            collectorNumber: card.collectorNumber,
            quantity: Value(quantity),
            board: Value(board),
            finish: Value(finish),
          ),
          onConflict: DoUpdate(
            (old) => DeckCardsCompanion.custom(quantity: old.quantity + Constant(quantity)),
            target: [deckCards.deckId, deckCards.scryfallUuid, deckCards.board, deckCards.finish],
          ),
        );
        await touchDeck(deckId);
      });

  Future<void> touchDeck(int deckId) => (update(decks)..where((d) => d.id.equals(deckId)))
      .write(DecksCompanion(updatedAt: Value(DateTime.now())));

  /// Copie possedute di una carta in una lista di sistema: di qualsiasi stampa e della stampa indicata.
  Stream<OwnedCount> watchOwned(ListKind kind, {required String oracleUuid, String? scryfallUuid}) {
    return customSelect(
      'SELECT COALESCE(SUM(i.quantity), 0) AS total, '
      'COALESCE(SUM(CASE WHEN i.scryfall_uuid = ? THEN i.quantity END), 0) AS exact '
      'FROM list_items i JOIN lists l ON l.id = i.list_id '
      'WHERE l.kind = ? AND i.oracle_uuid = ?',
      variables: [
        Variable.withString(scryfallUuid ?? ''),
        Variable.withString(kind.name),
        Variable.withString(oracleUuid),
      ],
      readsFrom: {listItems, lists},
    ).watchSingle().map((r) => OwnedCount(total: r.read<int>('total'), exact: r.read<int>('exact')));
  }
}

/// Riferimento a una stampa del catalogo da salvare nei dati utente.
class CardRef {
  const CardRef({
    required this.scryfallUuid,
    required this.oracleUuid,
    required this.setCode,
    required this.collectorNumber,
  });

  final String scryfallUuid;
  final String oracleUuid;
  final String setCode;
  final String collectorNumber;
}

class OwnedCount {
  const OwnedCount({required this.total, required this.exact});
  final int total;
  final int exact;

  static const zero = OwnedCount(total: 0, exact: 0);
}
