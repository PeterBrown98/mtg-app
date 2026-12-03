import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/catalog_sync/reconcile.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:mtg_companion/core/database/catalog/catalog_lookup.dart';
import 'package:mtg_companion/core/database/user/user_database.dart';
import 'package:mtg_companion/core/services/backup.dart';
import 'package:mtg_companion/core/services/csv.dart';
import 'package:mtg_companion/features/collection/collection_providers.dart';
import 'package:mtg_companion/features/collection/data/collection_csv.dart';

import 'helpers.dart';

void main() {
  group('CSV', () {
    test('virgolette, virgole e a capo nei campi; andata e ritorno', () {
      final rows = [
        ['Name', 'Count'],
        ['Atraxa, Praetors\' Voice', '1'],
        ['Say "hi"', '2'],
        ['Due\nrighe', '3'],
      ];
      expect(parseCsv(toCsv(rows)), rows);
      expect(parseCsv('﻿a,b\r\n1,2\r\n\r\n'), [['a', 'b'], ['1', '2']]);
    });

    test('formato Moxfield', () {
      final parsed = parseCollectionCsv('''
"Count","Tradelist Count","Name","Edition","Condition","Language","Foil","Tags","Last Modified","Collector Number"
"2","0","Sol Ring","cmm","Near Mint","Italian","foil","","2026-01-01","410"
"1","0","Lightning Bolt","","Lightly Played","English","","","",""
''');
      final r = parsed.rows;
      expect(r.map((x) => (x.quantity, x.name, x.setCode, x.collectorNumber, x.finish, x.condition, x.language)), [
        (2, 'Sol Ring', 'cmm', '410', CardFinish.foil, CardCondition.nm, 'it'),
        (1, 'Lightning Bolt', null, null, CardFinish.nonfoil, CardCondition.ex, 'en'),
      ]);
    });

    test('formato ManaBox (Scryfall ID)', () {
      final parsed = parseCollectionCsv(
        'Name,Set code,Set name,Collector number,Foil,Rarity,Quantity,ManaBox ID,Scryfall ID,Condition,Language\n'
        'Sol Ring,CMM,Commander Masters,410,normal,uncommon,3,1,abc-123,near_mint,en\n',
      );
      final row = parsed.rows.single;
      expect((row.quantity, row.scryfallId, row.setCode, row.finish, row.condition), (3, 'abc-123', 'cmm', CardFinish.nonfoil, CardCondition.nm));
    });
  });

  group('dati utente', () {
    late UserDatabase user;
    late CatalogDatabase catalog;
    late CatalogCard solRing;

    setUp(() async {
      user = UserDatabase(NativeDatabase.memory());
      catalog = CatalogDatabase.open(sampleCatalogDb);
      solRing = (await catalog.cardByName('Sol Ring'))!;
    });
    tearDown(() async {
      await user.close();
      await catalog.close();
    });

    CardRef refOf(CatalogCard c) => CardRef(
          scryfallUuid: c.scryfallUuid,
          oracleUuid: c.oracleUuid,
          setCode: c.setCode,
          collectorNumber: c.collectorNumber,
        );

    test('backup: esporta e ripristina tutto', () async {
      final listId = await user.createList('Binder');
      await user.addToList(listId, refOf(solRing), quantity: 3, condition: CardCondition.lp, language: 'it');
      final deckId = await user.createDeck('Atraxa', 'commander');
      await user.addCardToDeck(deckId, refOf(solRing), board: DeckBoard.commander);

      final json = await user.exportBackup();
      final other = UserDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      final result = await other.restoreBackup(json);

      expect(result, (lists: 4, decks: 1));
      final items = await other.select(other.listItems).get();
      expect((items.single.quantity, items.single.condition, items.single.language), (3, CardCondition.lp, 'it'));
      final cards = await other.select(other.deckCards).get();
      expect(cards.single.board, DeckBoard.commander);
      expect((await other.watchLists().first).map((l) => l.kind), contains(ListKind.collection));
    });

    test('backup non valido viene rifiutato', () async {
      expect(() => user.restoreBackup({'app': 'altro'}), throwsA(isA<BackupFormatException>()));
    });

    test('export CSV della collezione', () async {
      await user.addToList(1, refOf(solRing), quantity: 2, finish: CardFinish.foil);
      final items = await user.select(user.listItems).get();
      final csv = exportCollectionCsv([CollectionEntry(items.single, solRing)]);
      final back = parseCollectionCsv(csv).rows.single;
      expect((back.quantity, back.name, back.scryfallId, back.finish), (2, 'Sol Ring', solRing.scryfallUuid, CardFinish.foil));
    });

    test('riallineamento: ID cambiato ritrovato per set/numero, carta sparita marcata orfana', () async {
      await user.addToList(1, CardRef(
        scryfallUuid: 'vecchio-id',
        oracleUuid: 'vecchio-oracle',
        setCode: solRing.setCode,
        collectorNumber: solRing.collectorNumber,
      ));
      await user.addToList(1, const CardRef(
        scryfallUuid: 'sparita',
        oracleUuid: 'x',
        setCode: 'zzz',
        collectorNumber: '1',
      ));

      final orphans = await reconcileUserData(user, catalog);

      expect(orphans, 1);
      final items = {for (final i in await user.select(user.listItems).get()) i.setCode: i};
      expect(items[solRing.setCode]!.scryfallUuid, solRing.scryfallUuid);
      expect(items[solRing.setCode]!.oracleUuid, solRing.oracleUuid);
      expect(items[solRing.setCode]!.isOrphan, isFalse);
      expect(items['zzz']!.isOrphan, isTrue);
    });
  });
}
