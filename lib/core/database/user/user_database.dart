import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'user_tables.dart';

export 'user_tables.dart';

part 'user_database.g.dart';

/// Dati dell'utente (liste, collezione, mazzi). Mai toccato dagli aggiornamenti del catalogo.
@DriftDatabase(tables: [Lists, ListItems, DeckFolders, Decks, DeckCards, DeckTags, Players, PlayerDecks, PlayerMediaItems])
class UserDatabase extends _$UserDatabase {
  UserDatabase(super.executor);

  factory UserDatabase.open(File file) =>
      UserDatabase(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedSystemLists();
          await _seedDeckTags();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v2: la categoria singola diventa una lista di tag + elenco tag condiviso.
            await m.alterTable(TableMigration(
              deckCards,
              newColumns: [deckCards.tags],
              columnTransformer: {
                deckCards.tags: const CustomExpression<String>(
                  "CASE WHEN category IS NULL OR trim(category) = '' THEN '[]' ELSE json_array(trim(category)) END",
                ),
              },
            ));
            await m.createTable(deckTags);
            await _seedDeckTags();
            // I vecchi nomi di categoria entrano nell'elenco dei tag.
            await customStatement(
              'INSERT OR IGNORE INTO deck_tags (name, sort_order) '
              'SELECT DISTINCT j.value, 1000 FROM deck_cards, json_each(deck_cards.tags) j',
            );
          }
          if (from < 3) {
            // v3: profili dei giocatori per il Lifetap.
            await m.createTable(players);
            await m.createTable(playerDecks);
            await m.createTable(playerMediaItems);
          }
          if (from >= 3 && from < 4) {
            // v4: voce scelta per ogni giocatore (da v1/v2 la tabella è già creata completa).
            await m.addColumn(players, players.ttsVoice);
          }
          if (from >= 3 && from < 5) {
            // v5: immagini per categoria, frasi con bersaglio, niente più frase → immagine.
            await m.addColumn(playerMediaItems, playerMediaItems.mood);
            await m.addColumn(playerMediaItems, playerMediaItems.targetPlayerId);
            await customStatement('UPDATE player_media SET image_id = NULL');
            await customStatement(
              "UPDATE player_media SET moments = replace(moments, '\"bigHit\"', '\"damageTaken\"')",
            );
            final images = await (select(playerMediaItems)..where((i) => i.kind.equalsValue(PlayerMediaKind.image))).get();
            for (final image in images) {
              await (update(playerMediaItems)..where((i) => i.id.equals(image.id)))
                  .write(PlayerMediaItemsCompanion(mood: Value(moodFromLegacyMoments(image.moments))));
            }
          }
          if (from < 6) {
            // v6: cartelle dei mazzi.
            await m.createTable(deckFolders);
            await m.addColumn(decks, decks.folderId);
          }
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

  Future<void> _seedDeckTags() => batch((b) {
        for (final (i, name) in kDefaultDeckTags.indexed) {
          b.insert(deckTags, DeckTagsCompanion.insert(name: name, sortOrder: Value(i)), mode: InsertMode.insertOrIgnore);
        }
      });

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

  /// Copie di una carta (per oracle_uuid) in ciascun mazzo, escluso il "forse": id mazzo → copie.
  Stream<Map<int, int>> watchDeckCountsForOracle(String oracleUuid) {
    final total = deckCards.quantity.sum();
    final query = selectOnly(deckCards)
      ..addColumns([deckCards.deckId, total])
      ..where(deckCards.oracleUuid.equals(oracleUuid) & deckCards.board.equalsValue(DeckBoard.maybeboard).not())
      ..groupBy([deckCards.deckId]);
    return query.watch().map((rows) => {for (final r in rows) r.read(deckCards.deckId)!: r.read(total) ?? 0});
  }

  Future<int> createDeck(String name, String format, {int? folderId}) =>
      into(decks).insert(DecksCompanion.insert(name: name.trim(), format: format, folderId: Value(folderId)));

  // ------------------------------------------------------------ cartelle dei mazzi

  Stream<List<DeckFolder>> watchDeckFolders() =>
      (select(deckFolders)..orderBy([(f) => OrderingTerm.asc(f.name.collate(Collate.noCase))])).watch();

  Future<int> createDeckFolder(String name, {int? parentId}) =>
      into(deckFolders).insert(DeckFoldersCompanion.insert(name: name.trim(), parentId: Value(parentId)));

  Future<void> renameDeckFolder(int folderId, String name) =>
      (update(deckFolders)..where((f) => f.id.equals(folderId))).write(DeckFoldersCompanion(name: Value(name.trim())));

  /// Sposta una cartella dentro [parentId] (null = radice). Ignorato se si tenta di
  /// metterla dentro sé stessa o una sua sottocartella. Restituisce true se spostata.
  Future<bool> moveDeckFolder(int folderId, int? parentId) => transaction(() async {
        final all = await select(deckFolders).get();
        if (parentId != null && folderDescendants(all, folderId).contains(parentId)) return false;
        await (update(deckFolders)..where((f) => f.id.equals(folderId)))
            .write(DeckFoldersCompanion(parentId: Value(parentId)));
        return true;
      });

  /// Elimina una cartella senza perdere nulla: mazzi e sottocartelle salgono di un livello.
  Future<void> deleteDeckFolder(int folderId) => transaction(() async {
        final folder = await (select(deckFolders)..where((f) => f.id.equals(folderId))).getSingleOrNull();
        if (folder == null) return;
        await (update(deckFolders)..where((f) => f.parentId.equals(folderId)))
            .write(DeckFoldersCompanion(parentId: Value(folder.parentId)));
        await (update(decks)..where((d) => d.folderId.equals(folderId)))
            .write(DecksCompanion(folderId: Value(folder.parentId)));
        await (delete(deckFolders)..where((f) => f.id.equals(folderId))).go();
      });

  /// Sposta più mazzi nella cartella indicata (null = radice).
  Future<void> moveDecks(Iterable<int> deckIds, int? folderId) =>
      (update(decks)..where((d) => d.id.isIn(deckIds))).write(DecksCompanion(folderId: Value(folderId)));

  /// Copia completa di un mazzo (carte, quantità, board, tag) con il nome indicato, nella
  /// stessa cartella o in [folderId] se dato. Restituisce l'id della copia.
  Future<int> duplicateDeck(int deckId, {required String name, int? Function()? folderId}) =>
      transaction(() async {
        final deck = await (select(decks)..where((d) => d.id.equals(deckId))).getSingle();
        final copyId = await into(decks).insert(DecksCompanion.insert(
          name: name.trim(),
          format: deck.format,
          description: Value(deck.description),
          coverScryfallUuid: Value(deck.coverScryfallUuid),
          folderId: Value(folderId != null ? folderId() : deck.folderId),
        ));
        final cards = await (select(deckCards)..where((c) => c.deckId.equals(deckId))).get();
        await batch((b) {
          for (final c in cards) {
            b.insert(deckCards, c.toCompanion(false).copyWith(id: const Value.absent(), deckId: Value(copyId)));
          }
        });
        return copyId;
      });

  Future<void> deleteDecks(Iterable<int> deckIds) => (delete(decks)..where((d) => d.id.isIn(deckIds))).go();

  /// Aggiunge [quantity] copie di [card] al mazzo (incrementa se già presente nello stesso board).
  Future<void> addCardToDeck(
    int deckId,
    CardRef card, {
    DeckBoard board = DeckBoard.main,
    CardFinish finish = CardFinish.nonfoil,
    int quantity = 1,
    List<String> tags = const [],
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
        if (tags.isNotEmpty) {
          final row = await (select(deckCards)
                ..where((c) =>
                    c.deckId.equals(deckId) &
                    c.scryfallUuid.equals(card.scryfallUuid) &
                    c.board.equalsValue(board) &
                    c.finish.equalsValue(finish)))
              .getSingle();
          await setDeckCardTags(row.id, mergeTags(row.tags, tags));
          for (final t in tags) {
            await addDeckTag(t);
          }
        }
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

  /// Sposta una carta in un altro board (unendo quantità e tag se già presente lì).
  /// Restituisce l'id della riga risultante.
  Future<int> moveDeckCard(int cardId, DeckBoard board) => _relocateDeckCard(cardId, board: board);

  /// Sostituisce la stampa di una carta del mazzo (es. per un'altra illustrazione), unendo
  /// la riga a un'eventuale riga identica. Restituisce l'id della riga risultante.
  Future<int> changeDeckCardPrinting(int cardId, CardRef printing) => _relocateDeckCard(cardId, printing: printing);

  Future<int> _relocateDeckCard(int cardId, {DeckBoard? board, CardRef? printing}) => transaction(() async {
        final card = await (select(deckCards)..where((c) => c.id.equals(cardId))).getSingle();
        final targetBoard = board ?? card.board;
        final targetUuid = printing?.scryfallUuid ?? card.scryfallUuid;
        if (targetBoard == card.board && targetUuid == card.scryfallUuid) return cardId;
        final twin = await (select(deckCards)
              ..where((c) =>
                  c.id.equals(cardId).not() &
                  c.deckId.equals(card.deckId) &
                  c.scryfallUuid.equals(targetUuid) &
                  c.board.equalsValue(targetBoard) &
                  c.finish.equalsValue(card.finish)))
            .getSingleOrNull();
        final int result;
        if (twin != null) {
          await (update(deckCards)..where((c) => c.id.equals(twin.id))).write(DeckCardsCompanion(
            quantity: Value(twin.quantity + card.quantity),
            tags: Value(mergeTags(twin.tags, card.tags)),
          ));
          await (delete(deckCards)..where((c) => c.id.equals(cardId))).go();
          result = twin.id;
        } else {
          await (update(deckCards)..where((c) => c.id.equals(cardId))).write(DeckCardsCompanion(
            board: Value(targetBoard),
            scryfallUuid: Value(targetUuid),
            setCode: printing == null ? const Value.absent() : Value(printing.setCode),
            collectorNumber: printing == null ? const Value.absent() : Value(printing.collectorNumber),
            isOrphan: printing == null ? const Value.absent() : const Value(false),
          ));
          result = cardId;
        }
        await touchDeck(card.deckId);
        return result;
      });

  /// Imposta i tag di una carta del mazzo.
  Future<void> setDeckCardTags(int cardId, List<String> tags) =>
      (update(deckCards)..where((c) => c.id.equals(cardId)))
          .write(DeckCardsCompanion(tags: Value(mergeTags(const [], tags))));

  /// Selezione multipla: sposta più carte in un altro board (unendo le righe uguali).
  Future<void> moveDeckCards(Iterable<int> cardIds, DeckBoard board) => transaction(() async {
        for (final id in cardIds.toSet()) {
          await _relocateDeckCard(id, board: board);
        }
      });

  /// Selezione multipla: aggiunge [tag] a più carte, oppure lo toglie con `add: false`.
  Future<void> setTagOnDeckCards(Iterable<int> cardIds, String tag, {required bool add}) => transaction(() async {
        final rows = await (select(deckCards)..where((c) => c.id.isIn(cardIds))).get();
        final key = tag.trim().toLowerCase();
        for (final r in rows) {
          final tags = add ? mergeTags(r.tags, [tag]) : [for (final t in r.tags) if (t.toLowerCase() != key) t];
          await (update(deckCards)..where((c) => c.id.equals(r.id))).write(DeckCardsCompanion(tags: Value(tags)));
        }
      });

  /// Selezione multipla: rimuove più carte dal mazzo.
  Future<void> deleteDeckCards(Iterable<int> cardIds) => transaction(() async {
        final rows = await (select(deckCards)..where((c) => c.id.isIn(cardIds))).get();
        await (delete(deckCards)..where((c) => c.id.isIn(cardIds))).go();
        for (final deckId in {for (final r in rows) r.deckId}) {
          await touchDeck(deckId);
        }
      });

  /// Tag proposti per le carte dei mazzi, nell'ordine scelto dall'utente.
  Stream<List<DeckTag>> watchDeckTags() =>
      (select(deckTags)..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.id)])).watch();

  /// Aggiunge un tag in fondo all'elenco (ignorato se esiste già, anche con maiuscole diverse).
  /// Restituisce il nome effettivo del tag.
  Future<String> addDeckTag(String name) => transaction(() async {
        final clean = name.trim();
        final existing = await _deckTagByName(clean);
        if (existing != null) return existing.name;
        final maxOrder = deckTags.sortOrder.max();
        final last = await (selectOnly(deckTags)..addColumns([maxOrder])).map((r) => r.read(maxOrder)).getSingle();
        await into(deckTags).insert(DeckTagsCompanion.insert(name: clean, sortOrder: Value((last ?? -1) + 1)));
        return clean;
      });

  Future<DeckTag?> _deckTagByName(String name) async => (await select(deckTags).get())
      .where((t) => t.name.toLowerCase() == name.toLowerCase())
      .firstOrNull;

  /// Rinomina un tag nell'elenco e su tutte le carte dei mazzi che lo usano.
  Future<void> renameDeckTag(int tagId, String newName) => transaction(() async {
        final tag = await (select(deckTags)..where((t) => t.id.equals(tagId))).getSingle();
        final clean = newName.trim();
        if (clean.isEmpty || clean == tag.name) return;
        final clash = await _deckTagByName(clean);
        if (clash != null && clash.id != tagId) {
          await (delete(deckTags)..where((t) => t.id.equals(tagId))).go();
        } else {
          await (update(deckTags)..where((t) => t.id.equals(tagId))).write(DeckTagsCompanion(name: Value(clean)));
        }
        final target = clash != null && clash.id != tagId ? clash.name : clean;
        for (final c in await select(deckCards).get()) {
          if (!c.tags.contains(tag.name)) continue;
          await (update(deckCards)..where((x) => x.id.equals(c.id))).write(DeckCardsCompanion(
            tags: Value(mergeTags(const [], [for (final t in c.tags) t == tag.name ? target : t])),
          ));
        }
      });

  /// Toglie un tag dall'elenco proposto (le carte che lo usano lo mantengono).
  Future<void> deleteDeckTag(int tagId) => (delete(deckTags)..where((t) => t.id.equals(tagId))).go();

  /// Nuovo ordine dell'elenco dei tag.
  Future<void> reorderDeckTags(List<int> orderedIds) => batch((b) {
        for (final (i, id) in orderedIds.indexed) {
          b.update(deckTags, DeckTagsCompanion(sortOrder: Value(i)), where: (t) => t.id.equals(id));
        }
      });

  Future<void> touchDeck(int deckId) => (update(decks)..where((d) => d.id.equals(deckId)))
      .write(DecksCompanion(updatedAt: Value(DateTime.now())));

  /// Comandanti (e partner) di un mazzo, nell'ordine di inserimento.
  Future<List<DeckCard>> deckCommanders(int deckId) => (select(deckCards)
        ..where((c) => c.deckId.equals(deckId) & c.board.equalsValue(DeckBoard.commander))
        ..orderBy([(c) => OrderingTerm.asc(c.id)]))
      .get();

  // ---------------------------------------------------------------- Giocatori

  Stream<List<Player>> watchPlayers() =>
      (select(players)..orderBy([(p) => OrderingTerm.asc(p.name.collate(Collate.noCase))])).watch();

  Future<List<Player>> playersByIds(Iterable<int> ids) => (select(players)..where((p) => p.id.isIn(ids))).get();

  Stream<Player?> watchPlayer(int playerId) =>
      (select(players)..where((p) => p.id.equals(playerId))).watchSingleOrNull();

  /// Crea un giocatore; il colore di default ruota tra quelli disponibili.
  Future<int> createPlayer(String name, {int? colorIndex}) async {
    final count = await players.count().getSingle();
    return into(players).insert(PlayersCompanion.insert(name: name.trim(), colorIndex: Value(colorIndex ?? count)));
  }

  Future<void> updatePlayer(int playerId, PlayersCompanion changes) =>
      (update(players)..where((p) => p.id.equals(playerId))).write(changes);

  /// Elimina il giocatore con mazzi e contenuti. Restituisce i file da cancellare.
  Future<List<String>> deletePlayer(int playerId) => transaction(() async {
        final files = await playerFiles(playerId);
        await (delete(players)..where((p) => p.id.equals(playerId))).go();
        return files;
      });

  /// Tutti i file (foto, immagini dei mazzi, immagini e audio) di un giocatore.
  Future<List<String>> playerFiles(int playerId) async {
    final player = await (select(players)..where((p) => p.id.equals(playerId))).getSingleOrNull();
    final deckRows = await (select(playerDecks)..where((d) => d.playerId.equals(playerId))).get();
    final media = await (select(playerMediaItems)..where((m) => m.playerId.equals(playerId))).get();
    return [
      ?player?.photoFile,
      for (final d in deckRows) ?d.imageFile,
      for (final m in media) ?m.file,
    ];
  }

  /// Conteggi per l'elenco: (mazzi, immagini, frasi) per giocatore.
  Stream<Map<int, (int, int, int)>> watchPlayerCounts() => customSelect(
        'SELECT p.id, '
        '(SELECT COUNT(*) FROM player_decks d WHERE d.player_id = p.id) AS decks, '
        "(SELECT COUNT(*) FROM player_media m WHERE m.player_id = p.id AND m.kind = 'image') AS images, "
        "(SELECT COUNT(*) FROM player_media m WHERE m.player_id = p.id AND m.kind = 'phrase') AS phrases "
        'FROM players p',
        readsFrom: {players, playerDecks, playerMediaItems},
      ).watch().map((rows) => {
            for (final r in rows)
              r.read<int>('id'): (r.read<int>('decks'), r.read<int>('images'), r.read<int>('phrases')),
          });

  /// Mazzi di un giocatore, dal più usato di recente.
  Stream<List<PlayerDeck>> watchPlayerDecks(int playerId) => (select(playerDecks)
        ..where((d) => d.playerId.equals(playerId))
        ..orderBy([
          (d) => OrderingTerm(expression: d.lastUsedAt, mode: OrderingMode.desc, nulls: NullsOrder.last),
          (d) => OrderingTerm.desc(d.createdAt),
          (d) => OrderingTerm.desc(d.id),
        ]))
      .watch();

  Future<List<PlayerDeck>> playerDecksByIds(Iterable<int> ids) =>
      (select(playerDecks)..where((d) => d.id.isIn(ids))).get();

  Future<int> addPlayerDeck(PlayerDecksCompanion deck) => into(playerDecks).insert(deck);

  Future<void> updatePlayerDeck(int id, PlayerDecksCompanion changes) =>
      (update(playerDecks)..where((d) => d.id.equals(id))).write(changes);

  /// Elimina un mazzo del giocatore. Restituisce l'eventuale file immagine da cancellare.
  Future<String?> deletePlayerDeck(int id) => transaction(() async {
        final deck = await (select(playerDecks)..where((d) => d.id.equals(id))).getSingleOrNull();
        await (delete(playerDecks)..where((d) => d.id.equals(id))).go();
        return deck?.imageFile;
      });

  /// Segna il mazzo come usato ora (diventa il primo proposto).
  Future<void> markPlayerDeckUsed(int id) => (update(playerDecks)..where((d) => d.id.equals(id))).write(
        PlayerDecksCompanion.custom(lastUsedAt: currentDateAndTime, useCount: playerDecks.useCount + const Constant(1)),
      );

  Stream<List<PlayerMedia>> watchPlayerMedia(int playerId) => (select(playerMediaItems)
        ..where((m) => m.playerId.equals(playerId))
        ..orderBy([(m) => OrderingTerm.desc(m.createdAt), (m) => OrderingTerm.desc(m.id)]))
      .watch();

  /// Immagini e frasi dei giocatori indicati (per il motore delle reazioni).
  Future<List<PlayerMedia>> mediaOfPlayers(Iterable<int> playerIds) =>
      (select(playerMediaItems)..where((m) => m.playerId.isIn(playerIds))).get();

  Future<int> addPlayerMedia(PlayerMediaItemsCompanion media) => into(playerMediaItems).insert(_cleanMoments(media));

  Future<void> updatePlayerMedia(int id, PlayerMediaItemsCompanion changes) =>
      (update(playerMediaItems)..where((m) => m.id.equals(id))).write(_cleanMoments(changes));

  /// Elimina un'immagine o una frase. Restituisce l'eventuale file da cancellare.
  /// Le frasi abbinate a un'immagine eliminata restano, senza immagine.
  Future<String?> deletePlayerMedia(int id) => transaction(() async {
        final media = await (select(playerMediaItems)..where((m) => m.id.equals(id))).getSingleOrNull();
        await (delete(playerMediaItems)..where((m) => m.id.equals(id))).go();
        return media?.file;
      });

  PlayerMediaItemsCompanion _cleanMoments(PlayerMediaItemsCompanion c) =>
      c.moments.present ? c.copyWith(moments: Value(mergeTags(const [], c.moments.value))) : c;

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

/// Categoria di un'immagine dei vecchi schemi (≤ v4), dedotta dai suoi momenti.
Mood moodFromLegacyMoments(List<String> moments) {
  const positive = {'commanderDealt', 'eliminates', 'monarch', 'victory', 'damageDealt', 'lifeGained'};
  const negative = {'commanderTaken', 'bigHit', 'nearDeath', 'eliminated', 'damageTaken'};
  final pos = moments.where(positive.contains).length;
  final neg = moments.where(negative.contains).length;
  return pos > neg ? Mood.positive : (neg > pos ? Mood.negative : Mood.neutral);
}

/// Id della cartella [folderId] e di tutte le sue sottocartelle (a qualsiasi profondità).
Set<int> folderDescendants(List<DeckFolder> folders, int folderId) {
  final result = {folderId};
  var added = true;
  while (added) {
    added = false;
    for (final f in folders) {
      if (f.parentId != null && result.contains(f.parentId) && result.add(f.id)) added = true;
    }
  }
  return result;
}

/// Unisce liste di tag eliminando vuoti e duplicati (senza distinguere maiuscole), mantenendo l'ordine.
List<String> mergeTags(List<String> a, List<String> b) {
  final seen = <String>{};
  return [
    for (final t in [...a, ...b].map((t) => t.trim()))
      if (t.isNotEmpty && seen.add(t.toLowerCase())) t,
  ];
}
