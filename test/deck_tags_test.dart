import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/user/user_database.dart';
import 'package:mtg_companion/core/services/backup.dart';
import 'package:mtg_companion/features/collection/data/collection_csv.dart';
import 'package:mtg_companion/features/deckbuilder/data/deck_analysis.dart';
import 'package:mtg_companion/features/deckbuilder/data/deck_csv.dart';

const _a = CardRef(scryfallUuid: 'print-a', oracleUuid: 'oracle-1', setCode: 'aaa', collectorNumber: '1');
const _b = CardRef(scryfallUuid: 'print-b', oracleUuid: 'oracle-1', setCode: 'bbb', collectorNumber: '7');

void main() {
  late UserDatabase db;
  late int deckId;

  setUp(() async {
    db = UserDatabase(NativeDatabase.memory());
    deckId = await db.createDeck('Test', 'commander');
  });
  tearDown(() => db.close());

  Future<List<DeckCard>> cards() => db.select(db.deckCards).get();

  test('tag di default creati al primo avvio', () async {
    final tags = await db.watchDeckTags().first;
    expect(tags.map((t) => t.name), kDefaultDeckTags);
  });

  test('aggiunta tag: niente duplicati con maiuscole diverse, in fondo all\'elenco', () async {
    expect(await db.addDeckTag('  removal '), 'removal');
    expect(await db.addDeckTag('RAMP'), 'Ramp');
    final tags = await db.watchDeckTags().first;
    expect(tags.last.name, 'removal');
    expect(tags.length, kDefaultDeckTags.length + 1);
  });

  test('tag multipli su una carta e rinomina globale', () async {
    await db.addCardToDeck(deckId, _a);
    final row = (await cards()).single;
    await db.setDeckCardTags(row.id, ['Ramp', 'Draw', 'ramp', ' ']);
    expect((await cards()).single.tags, ['Ramp', 'Draw']);

    final ramp = (await db.watchDeckTags().first).firstWhere((t) => t.name == 'Ramp');
    await db.renameDeckTag(ramp.id, 'Mana');
    expect((await cards()).single.tags, ['Mana', 'Draw']);
    expect((await db.watchDeckTags().first).map((t) => t.name), contains('Mana'));

    // Rinominare su un tag esistente unisce i due tag.
    final mana = (await db.watchDeckTags().first).firstWhere((t) => t.name == 'Mana');
    await db.renameDeckTag(mana.id, 'draw');
    expect((await cards()).single.tags, ['Draw']);
    expect((await db.watchDeckTags().first).where((t) => t.name == 'Mana'), isEmpty);
  });

  test('cambio versione e spostamento di board uniscono righe e tag', () async {
    await db.addCardToDeck(deckId, _a, quantity: 2);
    await db.addCardToDeck(deckId, _b);
    var rows = await cards();
    final rowA = rows.firstWhere((r) => r.scryfallUuid == _a.scryfallUuid);
    final rowB = rows.firstWhere((r) => r.scryfallUuid == _b.scryfallUuid);
    await db.setDeckCardTags(rowA.id, ['Ramp']);
    await db.setDeckCardTags(rowB.id, ['Draw']);

    final merged = await db.changeDeckCardPrinting(rowA.id, _b);
    rows = await cards();
    expect(merged, rowB.id);
    expect(rows.single.quantity, 3);
    expect(rows.single.tags, ['Draw', 'Ramp']);

    final moved = await db.moveDeckCard(merged, DeckBoard.maybeboard);
    expect(moved, merged);
    expect((await cards()).single.board, DeckBoard.maybeboard);

    final back = await db.changeDeckCardPrinting(moved, _a);
    final row = (await cards()).single;
    expect(back, moved);
    expect((row.scryfallUuid, row.setCode, row.collectorNumber), ('print-a', 'aaa', '1'));
  });

  test('backup: tag delle carte ed elenco dei tag; i backup v1 con "category" restano leggibili', () async {
    await db.addCardToDeck(deckId, _a);
    await db.setDeckCardTags((await cards()).single.id, ['Ramp', 'Combo']);
    await db.addDeckTag('Combo');
    final json = await db.exportBackup();
    expect(json['backup_version'], kBackupVersion);

    final other = UserDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await other.restoreBackup(json);
    expect((await other.select(other.deckCards).get()).single.tags, ['Ramp', 'Combo']);
    expect((await other.watchDeckTags().first).last.name, 'Combo');

    final v1 = {
      'app': 'mtg_companion',
      'backup_version': 1,
      'lists': [],
      'decks': [
        {
          'name': 'Vecchio',
          'format': 'commander',
          'cards': [
            {
              'scryfall_uuid': 'x',
              'oracle_uuid': 'y',
              'set_code': 'zzz',
              'collector_number': '1',
              'quantity': 1,
              'finish': 'nonfoil',
              'board': 'main',
              'category': 'Removal',
            },
          ],
        },
      ],
    };
    await other.restoreBackup(v1);
    expect((await other.select(other.deckCards).get()).single.tags, ['Removal']);
    // Senza elenco nel backup v1, quello esistente resta.
    expect((await other.watchDeckTags().first).map((t) => t.name), contains('Combo'));
  });

  test('migrazione v1 â†’ v2: la categoria diventa un tag', () async {
    final schema = File('test/fixtures/user_db_v1.sql').readAsStringSync();
    final old = UserDatabase(NativeDatabase.memory(setup: (raw) {
      for (final stmt in schema.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty)) {
        raw.execute(stmt);
      }
      raw.execute("INSERT INTO decks (name, format) VALUES ('D', 'commander')");
      raw.execute(
        'INSERT INTO deck_cards (scryfall_uuid, oracle_uuid, set_code, collector_number, deck_id, quantity, category) '
        "VALUES ('u1', 'o1', 'aaa', '1', 1, 1, 'Removal'), ('u2', 'o2', 'aaa', '2', 1, 2, NULL)",
      );
      raw.execute('PRAGMA user_version = 1');
    }));
    addTearDown(old.close);

    final rows = await old.select(old.deckCards).get();
    expect({for (final r in rows) r.scryfallUuid: r.tags}, {'u1': ['Removal'], 'u2': <String>[]});
    expect(rows.map((r) => r.quantity), [1, 2]);
    final tags = (await old.watchDeckTags().first).map((t) => t.name).toList();
    expect(tags, [...kDefaultDeckTags, 'Removal']);
    final version = await old.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), old.schemaVersion);
  });

  test('CSV mazzo: board e tag, andata e ritorno; aggiunta con tag', () async {
    await db.addCardToDeck(deckId, _a, quantity: 2, tags: ['Ramp', 'Combo']);
    await db.addCardToDeck(deckId, _b, board: DeckBoard.sideboard);
    expect((await cards()).firstWhere((c) => c.scryfallUuid == _a.scryfallUuid).tags, ['Ramp', 'Combo']);
    // Il nuovo tag entra nell'elenco comune.
    expect((await db.watchDeckTags().first).map((t) => t.name), contains('Combo'));

    final rows = await cards();
    final csv = exportDeckCsv([
      for (final r in rows)
        DeckEntry(row: r, card: null, ownership: Ownership.missing, missing: 0, missingCostCents: 0),
    ]);
    final parsed = parseCollectionCsv(csv).rows;
    expect(parsed.map((r) => (r.quantity, r.scryfallId, parseDeckBoard(r.board), r.tags.join('|'))), [
      (2, 'print-a', DeckBoard.main, 'Ramp|Combo'),
      (1, 'print-b', DeckBoard.sideboard, ''),
    ]);

    // Formati esterni: sezioni con nomi diversi e tag separati da ";".
    final ext = parseCollectionCsv('''
Quantity,Name,Section,Category
1,Sol Ring,Commander,
1,Opt,Considering,"Draw; Cantrip"
''').rows;
    expect(ext.map((r) => (parseDeckBoard(r.board), r.tags.join('|'))), [
      (DeckBoard.commander, ''),
      (DeckBoard.maybeboard, 'Draw|Cantrip'),
    ]);
  });

  test('selezione multipla: sposta, tagga e rimuove più carte insieme', () async {
    await db.addCardToDeck(deckId, _a);
    await db.addCardToDeck(deckId, _a, board: DeckBoard.sideboard, tags: ['Draw']);
    await db.addCardToDeck(deckId, _b);
    final ids = [for (final c in await cards()) c.id];

    await db.setTagOnDeckCards(ids, 'Ramp', add: true);
    expect([for (final c in await cards()) c.tags], [['Ramp'], ['Draw', 'Ramp'], ['Ramp']]);
    await db.setTagOnDeckCards(ids.take(2), 'ramp', add: false);
    expect([for (final c in await cards()) c.tags], [<String>[], ['Draw'], ['Ramp']]);

    await db.moveDeckCards(ids, DeckBoard.maybeboard);
    var rows = await cards();
    expect(rows.length, 2, reason: 'le due copie di print-a si uniscono');
    expect(rows.every((c) => c.board == DeckBoard.maybeboard), isTrue);
    final a = rows.firstWhere((c) => c.scryfallUuid == 'print-a');
    expect(a.quantity, 2);
    expect(a.tags, ['Draw']);

    await db.deleteDeckCards([a.id]);
    rows = await cards();
    expect(rows.single.scryfallUuid, 'print-b');
  });

  test('cartelle: sottocartelle, spostamenti senza cicli, eliminazione che non perde nulla', () async {
    final a = await db.createDeckFolder('Commander');
    final b = await db.createDeckFolder('Amici', parentId: a);
    final c = await db.createDeckFolder('Vecchi', parentId: b);
    await db.moveDecks([deckId], c);

    expect(await db.moveDeckFolder(a, c), isFalse, reason: 'una cartella non può finire dentro sé stessa');
    expect(await db.moveDeckFolder(c, null), isTrue);
    expect(folderDescendants(await db.select(db.deckFolders).get(), a), {a, b});

    await db.moveDeckFolder(c, b);
    await db.deleteDeckFolder(b);
    final folders = await db.select(db.deckFolders).get();
    expect(folders.map((f) => f.id), unorderedEquals([a, c]));
    expect(folders.firstWhere((f) => f.id == c).parentId, a, reason: 'la sottocartella sale di un livello');
    expect((await db.watchDeck(deckId).first).folderId, c);
  });

  test('duplica un mazzo con carte, board e tag; elimina più mazzi', () async {
    await db.addCardToDeck(deckId, _a, quantity: 2, tags: ['Ramp']);
    await db.addCardToDeck(deckId, _b, board: DeckBoard.sideboard);
    final folder = await db.createDeckFolder('Copie');
    final copy = await db.duplicateDeck(deckId, name: 'Test (copia)', folderId: () => folder);
    final deck = await db.watchDeck(copy).first;
    expect((deck.name, deck.format, deck.folderId), ('Test (copia)', 'commander', folder));
    final cards = await db.watchDeckCards(copy).first;
    expect(cards.length, 2);
    final a = cards.firstWhere((c) => c.scryfallUuid == 'print-a');
    expect(a.quantity, 2);
    expect(a.tags, ['Ramp']);
    expect(cards.firstWhere((c) => c.scryfallUuid == 'print-b').board, DeckBoard.sideboard);

    await db.deleteDecks([deckId, copy]);
    expect(await db.select(db.decks).get(), isEmpty);
    expect(await db.select(db.deckCards).get(), isEmpty);
  });

  test('backup v5: le cartelle e la cartella dei mazzi sopravvivono al ripristino', () async {
    final a = await db.createDeckFolder('Commander');
    final b = await db.createDeckFolder('Amici', parentId: a);
    await db.moveDecks([deckId], b);
    final json = await db.exportBackup();
    expect(json['backup_version'], 5);

    final other = UserDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await other.restoreBackup(json);
    final folders = await other.select(other.deckFolders).get();
    final amici = folders.firstWhere((f) => f.name == 'Amici');
    expect(folders.firstWhere((f) => f.id == amici.parentId).name, 'Commander');
    expect((await other.select(other.decks).get()).single.folderId, amici.id);
  });
}
