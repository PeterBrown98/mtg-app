import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/catalog/catalog_constants.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:mtg_companion/core/database/catalog/catalog_lookup.dart';
import 'package:mtg_companion/core/database/user/user_database.dart';
import 'package:mtg_companion/features/deckbuilder/data/deck_analysis.dart';
import 'package:mtg_companion/features/deckbuilder/data/deck_text.dart';

import 'helpers.dart';

CatalogCard card(
  String uuid, {
  String? oracle,
  String name = 'Card',
  String type = 'Instant',
  String? cost,
  double cmc = 1,
  int colors = 0,
  int identity = 0,
  int legal = 0xFFFFF,
  int? price = 100,
  String? text,
}) =>
    CatalogCard(
      scryfallUuid: uuid,
      printingId: 1,
      oracleId: 1,
      oracleUuid: oracle ?? 'o-$uuid',
      name: name,
      nameIt: null,
      manaCost: cost,
      typeLine: type,
      oracleText: text,
      cmc: cmc,
      colors: colors,
      colorIdentity: identity,
      legalMask: legal,
      setCode: 'tst',
      setName: 'Test',
      collectorNumber: '1',
      rarity: 'common',
      lang: 'en',
      priceCents: price,
      foilPriceCents: null,
      hasBackImage: false,
    );

var _id = 0;
DeckCard row(CatalogCard c, {int qty = 1, DeckBoard board = DeckBoard.main}) => DeckCard(
      id: ++_id,
      deckId: 1,
      scryfallUuid: c.scryfallUuid,
      oracleUuid: c.oracleUuid,
      setCode: c.setCode,
      collectorNumber: c.collectorNumber,
      isOrphan: false,
      quantity: qty,
      finish: CardFinish.nonfoil,
      board: board,
      tags: const [],
    );

void main() {
  group('possesso e costo per completare', () {
    final bolt = card('bolt-a', oracle: 'bolt', name: 'Lightning Bolt', cost: '{R}', colors: 8, identity: 8, price: 200);
    final island = card('island', name: 'Island', type: 'Basic Land — Island', identity: 2, cmc: 0, price: 10);

    DeckAnalysis analyze(List<DeckCard> rows, CollectionCounts collection) => analyzeDeck(
          format: 'casual',
          rows: rows,
          cards: {bolt.scryfallUuid: bolt, island.scryfallUuid: island},
          collection: collection,
          minPriceByOracle: {'bolt': 150},
        );

    test('stampa esatta, altra edizione, mancante', () {
      final rows = [row(bolt, qty: 4)];
      expect(analyze(rows, const CollectionCounts(byPrinting: {'bolt-a': 4}, byOracle: {'bolt': 4}))
          .entries.single.ownership, Ownership.exact);
      expect(analyze(rows, const CollectionCounts(byPrinting: {'bolt-b': 4}, byOracle: {'bolt': 4}))
          .entries.single.ownership, Ownership.otherPrinting);

      final partial = analyze(rows, const CollectionCounts(byPrinting: {'bolt-a': 1}, byOracle: {'bolt': 1}));
      expect(partial.entries.single.ownership, Ownership.missing);
      expect(partial.missingCards, 3);
      expect(partial.missingCostCents, 3 * 150); // prezzo della stampa più economica
    });

    test('valore, curva e fonti di mana', () {
      final a = analyze([
        row(bolt, qty: 4),
        row(island, qty: 10),
        row(bolt, qty: 1, board: DeckBoard.maybeboard),
        row(bolt, qty: 2, board: DeckBoard.sideboard),
      ], CollectionCounts.empty);
      expect(a.valueCents, 4 * 200 + 10 * 10); // sideboard e forse non contano
      expect(a.curve[1], 4);
      expect(a.pips[MtgColor.red], 4);
      expect(a.landSources[MtgColor.blue], 10);
      expect(a.averageCmc, 1);
    });
  });

  group('regole dei formati', () {
    test('commander: dimensione, singleton, identità, comandante', () {
      final atraxa = card('atraxa', name: 'Atraxa', type: 'Legendary Creature', identity: 1 | 2 | 4 | 16);
      final bolt = card('bolt', name: 'Lightning Bolt', identity: 8);
      final ring = card('ring', name: 'Sol Ring', identity: 0);
      final forest = card('forest', name: 'Forest', type: 'Basic Land — Forest', identity: 16);
      final rows = [
        row(atraxa, board: DeckBoard.commander),
        row(bolt),
        row(ring, qty: 2),
        row(forest, qty: 30),
      ];
      final a = analyzeDeck(
        format: 'commander',
        rows: rows,
        cards: {for (final c in [atraxa, bolt, ring, forest]) c.scryfallUuid: c},
        collection: CollectionCounts.empty,
        minPriceByOracle: const {},
      );
      final kinds = a.issues.map((i) => (i.kind, i.cardName)).toList();
      expect(kinds, contains((DeckIssueKind.deckSize, null)));
      expect(kinds, contains((DeckIssueKind.outsideIdentity, 'Lightning Bolt')));
      expect(kinds, contains((DeckIssueKind.tooManyCopies, 'Sol Ring')));
      expect(kinds, isNot(contains((DeckIssueKind.tooManyCopies, 'Forest')))); // terre base illimitate
      expect(kinds, isNot(contains((DeckIssueKind.noCommander, null))));
    });

    test('costruito: 60 carte, max 4 copie, legalità', () {
      final banned = card('ring', name: 'Sol Ring', legal: 0);
      final bolt = card('bolt', name: 'Lightning Bolt');
      final a = analyzeDeck(
        format: 'modern',
        rows: [row(bolt, qty: 5), row(banned)],
        cards: {bolt.scryfallUuid: bolt, banned.scryfallUuid: banned},
        collection: CollectionCounts.empty,
        minPriceByOracle: const {},
      );
      final kinds = a.issues.map((i) => i.kind).toSet();
      expect(kinds, containsAll([DeckIssueKind.deckSize, DeckIssueKind.tooManyCopies, DeckIssueKind.notLegal]));
    });

    test('casual: nessun controllo', () {
      final bolt = card('bolt');
      final a = analyzeDeck(
        format: 'casual',
        rows: [row(bolt, qty: 9)],
        cards: {bolt.scryfallUuid: bolt},
        collection: CollectionCounts.empty,
        minPriceByOracle: const {},
      );
      expect(a.issues, isEmpty);
    });
  });

  group('formato testo', () {
    test('sezioni, set/numero, foil, MTGO e righe non valide', () {
      final parsed = parseDeckText('''
Commander
1 Atraxa, Praetors' Voice (2X2) 190

Deck
1x Sol Ring (CMM) 410 *F*
4 Lightning Bolt
SB: 2 Counterspell
// commento
non è una carta
''');
      expect(parsed.lines.map((l) => (l.quantity, l.name, l.board, l.setCode, l.collectorNumber, l.finish)), [
        (1, "Atraxa, Praetors' Voice", DeckBoard.commander, '2x2', '190', CardFinish.nonfoil),
        (1, 'Sol Ring', DeckBoard.main, 'cmm', '410', CardFinish.foil),
        (4, 'Lightning Bolt', DeckBoard.main, null, null, CardFinish.nonfoil),
        (2, 'Counterspell', DeckBoard.sideboard, null, null, CardFinish.nonfoil),
      ]);
      expect(parsed.unparsed, ['non è una carta']);
    });

    test('esportazione e reimportazione', () {
      final ring = card('ring', name: 'Sol Ring');
      final text = exportDeckText([(row(ring, qty: 1, board: DeckBoard.commander), ring), (row(ring, qty: 2), ring)]);
      expect(text, 'Commander\n1 Sol Ring (TST) 1\n\nDeck\n2 Sol Ring (TST) 1');
      final back = parseDeckText(text).lines;
      expect(back.map((l) => (l.board, l.quantity)), [(DeckBoard.commander, 1), (DeckBoard.main, 2)]);
    });
  });

  group('ricerca nel catalogo per import', () {
    late CatalogDatabase db;
    setUpAll(() => db = CatalogDatabase.open(sampleCatalogDb));
    tearDownAll(() => db.close());

    test('per set e numero, per nome inglese/italiano/faccia frontale', () async {
      expect((await db.cardBySetNumber('CMM', '410'))?.name, 'Sol Ring');
      expect((await db.cardByName('sol ring'))?.name, 'Sol Ring');
      expect((await db.cardByName('Anello Solare'))?.name, 'Sol Ring');
      expect((await db.cardByName('Delver of Secrets'))?.name, 'Delver of Secrets // Insectile Aberration');
      expect(await db.cardByName('Carta inesistente'), isNull);
    });

    test('lookup per UUID e prezzo minimo per carta', () async {
      final ring = (await db.cardByName('Sol Ring'))!;
      final found = await db.cardsByUuid([ring.scryfallUuid, 'non-esiste']);
      expect(found.keys, [ring.scryfallUuid]);
      expect((await db.minPriceByOracle([ring.oracleUuid]))[ring.oracleUuid], 103);
    });
  });
}
