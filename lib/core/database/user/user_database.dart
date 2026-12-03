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
  Future<void> addOneToList(int listId, CardRef card, {CardFinish finish = CardFinish.nonfoil}) =>
      addToList(listId, card, finish: finish);

  /// Aggiunge [quantity] copie alla lista (somma alla riga con stessa stampa, finitura,
  /// condizione e lingua, se esiste).
  Future<void> addToList(
    int listId,
    CardRef card, {
    int quantity = 1,
    CardFinish finish = CardFinish.nonfoil,
    CardCondition condition = CardCondition.nm,
    String language = 'en',
  }) async {
    await into(listItems).insert(
      ListItemsCompanion.insert(
        listId: listId,
        scryfallUuid: card.scryfallUuid,
        oracleUuid: card.oracleUuid,
        setCode: card.setCode,
        collectorNumber: card.collectorNumber,
        quantity: Value(quantity),
        finish: Value(finish),
        condition: Value(condition),
        language: Value(language),
      ),
      onConflict: DoUpdate(
        (old) => ListItemsCompanion.custom(
          quantity: old.quantity + Constant(quantity),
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

  Future<void> renameList(int listId, String name) =>
      (update(lists)..where((l) => l.id.equals(listId))).write(ListsCompanion(name: Value(name.trim())));

  /// Elimina una lista personalizzata (le liste di sistema non si eliminano).
  Future<void> deleteList(int listId) =>
      (delete(lists)..where((l) => l.id.equals(listId) & l.kind.equalsValue(ListKind.custom))).go();

  Stream<List<ListItem>> watchListItems(int listId) => (select(listItems)
        ..where((i) => i.listId.equals(listId))
        ..orderBy([(i) => OrderingTerm.desc(i.addedAt), (i) => OrderingTerm.desc(i.id)]))
      .watch();

  /// Tutte le righe di tutte le liste (per i riepiloghi).
  Stream<List<ListItem>> watchAllListItems() => select(listItems).watch();

  /// Imposta la quantità; a zero la riga viene eliminata.
  Future<void> setListItemQuantity(int itemId, int quantity) => quantity <= 0
      ? (delete(listItems)..where((i) => i.id.equals(itemId))).go()
      : (update(listItems)..where((i) => i.id.equals(itemId)))
          .write(ListItemsCompanion(quantity: Value(quantity), updatedAt: Value(DateTime.now())));

  /// Cambia finitura, condizione e lingua. Se esiste già una riga identica nella stessa
  /// lista le quantità vengono unite.
  Future<void> updateListItemAttributes(
    int itemId, {
    required CardFinish finish,
    required CardCondition condition,
    required String language,
  }) =>
      transaction(() async {
        final item = await (select(listItems)..where((i) => i.id.equals(itemId))).getSingle();
        final twin = await (select(listItems)
              ..where((i) =>
                  i.id.equals(itemId).not() &
                  i.listId.equals(item.listId) &
                  i.scryfallUuid.equals(item.scryfallUuid) &
                  i.finish.equalsValue(finish) &
                  i.condition.equalsValue(condition) &
                  i.language.equals(language)))
            .getSingleOrNull();
        if (twin != null) {
          await setListItemQuantity(twin.id, twin.quantity + item.quantity);
          await setListItemQuantity(itemId, 0);
        } else {
          await (update(listItems)..where((i) => i.id.equals(itemId))).write(ListItemsCompanion(
            finish: Value(finish),
            condition: Value(condition),
            language: Value(language),
            updatedAt: Value(DateTime.now()),
          ));
        }
      });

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

  Stream<Deck> watchDeck(int deckId) => (select(decks)..where((d) => d.id.equals(deckId))).watchSingle();

  Stream<List<DeckCard>> watchDeckCards(int deckId) =>
      (select(deckCards)..where((c) => c.deckId.equals(deckId))).watch();

  /// Tutte le carte di tutti i mazzi (per i riepiloghi nell'elenco mazzi).
  Stream<List<DeckCard>> watchAllDeckCards() => select(deckCards).watch();

  Future<void> updateDeck(int deckId, {String? name, String? format, String? coverScryfallUuid}) =>
      (update(decks)..where((d) => d.id.equals(deckId))).write(DecksCompanion(
        name: name == null ? const Value.absent() : Value(name.trim()),
        format: format == null ? const Value.absent() : Value(format),
        coverScryfallUuid: coverScryfallUuid == null ? const Value.absent() : Value(coverScryfallUuid),
        updatedAt: Value(DateTime.now()),
      ));

  Future<void> deleteDeck(int deckId) => (delete(decks)..where((d) => d.id.equals(deckId))).go();

  /// Imposta la quantità di una carta del mazzo; a zero la rimuove.
  Future<void> setDeckCardQuantity(int cardId, int quantity) => transaction(() async {
        final card = await (select(deckCards)..where((c) => c.id.equals(cardId))).getSingle();
        if (quantity <= 0) {
          await (delete(deckCards)..where((c) => c.id.equals(cardId))).go();
        } else {
          await (update(deckCards)..where((c) => c.id.equals(cardId)))
              .write(DeckCardsCompanion(quantity: Value(quantity)));
        }
        await touchDeck(card.deckId);
      });

  /// Sposta una carta in un altro board (unendo le quantità se già presente lì).
  Future<void> moveDeckCard(int cardId, DeckBoard board) => transaction(() async {
        final card = await (select(deckCards)..where((c) => c.id.equals(cardId))).getSingle();
        if (card.board == board) return;
        final twin = await (select(deckCards)
              ..where((c) =>
                  c.deckId.equals(card.deckId) &
                  c.scryfallUuid.equals(card.scryfallUuid) &
                  c.board.equalsValue(board) &
                  c.finish.equalsValue(card.finish)))
            .getSingleOrNull();
        if (twin != null) {
          await (update(deckCards)..where((c) => c.id.equals(twin.id)))
              .write(DeckCardsCompanion(quantity: Value(twin.quantity + card.quantity)));
          await (delete(deckCards)..where((c) => c.id.equals(cardId))).go();
        } else {
          await (update(deckCards)..where((c) => c.id.equals(cardId))).write(DeckCardsCompanion(board: Value(board)));
        }
        await touchDeck(card.deckId);
      });

  /// Categoria personalizzata (es. Ramp, Removal); vuota = nessuna.
  Future<void> setDeckCardCategory(int cardId, String? category) =>
      (update(deckCards)..where((c) => c.id.equals(cardId))).write(DeckCardsCompanion(
        category: Value(category == null || category.trim().isEmpty ? null : category.trim()),
      ));

  Future<void> touchDeck(int deckId) => (update(decks)..where((d) => d.id.equals(deckId)))
      .write(DecksCompanion(updatedAt: Value(DateTime.now())));

  /// Copie possedute nella collezione, raggruppate per stampa: (scryfallUuid, oracleUuid, quantità).
  Stream<List<(String, String, int)>> watchCollectionCounts() => customSelect(
        'SELECT i.scryfall_uuid, i.oracle_uuid, SUM(i.quantity) AS q '
        'FROM list_items i JOIN lists l ON l.id = i.list_id WHERE l.kind = ? '
        'GROUP BY i.scryfall_uuid, i.oracle_uuid',
        variables: [Variable.withString(ListKind.collection.name)],
        readsFrom: {listItems, lists},
      ).watch().map((rows) => [
            for (final r in rows) (r.read<String>('scryfall_uuid'), r.read<String>('oracle_uuid'), r.read<int>('q')),
          ]);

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
