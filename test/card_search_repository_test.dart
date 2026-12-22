import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/catalog/catalog_constants.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:mtg_companion/features/cards_search/data/card_detail.dart';
import 'package:mtg_companion/features/cards_search/data/card_search_repository.dart';
import 'package:mtg_companion/features/cards_search/data/search_query.dart';

import 'helpers.dart';

/// Il catalogo di prova contiene: Bonecrusher Giant, Counterspell, Delver of Secrets,
/// Fire // Ice, Lightning Bolt, Sol Ring, Valakut Awakening, Adrix and Nev, Aesi.
void main() {
  late CatalogDatabase db;
  late CardSearchRepository repo;

  setUpAll(() {
    db = CatalogDatabase.open(sampleCatalogDb);
    repo = CardSearchRepository(db);
  });
  tearDownAll(() => db.close());

  Future<List<String>> names(SearchQuery q) async =>
      (await repo.page(q, 0)).map((c) => c.name).toList();

  test('senza filtri restituisce tutte le carte, con conteggio coerente', () async {
    expect(await repo.count(SearchQuery.empty), 9);
    expect(await names(SearchQuery.empty), hasLength(9));
  });

  group('testo', () {
    test('sottostringa (trigram) in inglese e italiano', () async {
      expect(await names(const SearchQuery(text: 'bolt')), ['Lightning Bolt']);
      expect(await names(const SearchQuery(text: 'fulmine')), ['Lightning Bolt']);
      expect(await names(const SearchQuery(text: 'aberra')), ['Delver of Secrets // Insectile Aberration']);
    });

    test('query corte: prefisso del nome', () async {
      expect(await names(const SearchQuery(text: 'So')), ['Sol Ring']);
      expect(await names(const SearchQuery(text: 'An')), ['Sol Ring']); // "Anello Solare"
    });

    test('caratteri speciali non rompono la query', () async {
      expect(await repo.count(const SearchQuery(text: '"%_')), 0);
      expect(await repo.count(const SearchQuery(text: 'a"b')), 0);
    });

    test('rilevanza: prima il nome che inizia con il testo', () async {
      final result = await names(const SearchQuery(text: 'ice'));
      expect(result.first, 'Fire // Ice');
    });
  });

  group('colori', () {
    const blue = 2, red = 8;

    test('inclusi / esatti / al massimo', () async {
      final including = await names(const SearchQuery(colors: blue));
      expect(including, containsAll(['Counterspell', 'Fire // Ice']));

      final exact = await names(const SearchQuery(colors: blue, colorMatch: ColorMatch.exact));
      expect(exact, contains('Counterspell'));
      expect(exact, isNot(contains('Fire // Ice')));

      final atMost = await names(const SearchQuery(colors: blue | red, colorMatch: ColorMatch.atMost));
      expect(atMost, containsAll(['Fire // Ice', 'Lightning Bolt', 'Counterspell', 'Sol Ring']));
      expect(atMost, contains('Bonecrusher Giant // Stomp')); // mono-rosso
      expect(atMost, isNot(contains('Adrix and Nev, Twincasters'))); // verde-blu
    });

    test('incolore', () async {
      expect(await names(const SearchQuery(colorless: true)), ['Sol Ring']);
    });

    test('identità di colore (Commander)', () async {
      final mono = await names(const SearchQuery(identity: blue));
      expect(mono, containsAll(['Counterspell', 'Sol Ring']));
      expect(mono, isNot(contains('Fire // Ice')));
    });
  });

  test('tipo, sottotipo (anche italiano) e valore di mana', () async {
    expect(await names(SearchQuery(types: CardType.instant.bit)),
        containsAll(['Counterspell', 'Lightning Bolt', 'Fire // Ice']));
    expect(await names(const SearchQuery(subtype: 'wizard')),
        containsAll(['Delver of Secrets // Insectile Aberration', 'Adrix and Nev, Twincasters']));
    // Solo Delver ha una traduzione italiana con "Mago" nel tipo.
    expect(await names(const SearchQuery(subtype: 'mago')), ['Delver of Secrets // Insectile Aberration']);
    // Le split sommano i costi: Fire // Ice ha valore di mana 4.
    expect(await names(const SearchQuery(cmcMin: 4)),
        unorderedEquals(['Adrix and Nev, Twincasters', 'Aesi, Tyrant of Gyre Strait', 'Fire // Ice']));
    expect(await names(const SearchQuery(cmcMin: 5, cmcMax: 6)), ['Aesi, Tyrant of Gyre Strait']);
  });

  test('rarità, set, formato, testo e prezzo', () async {
    // Basta una stampa con la rarità richiesta (Sol Ring è anche mitica in CMM).
    expect(await names(SearchQuery(rarities: Rarity.mythic.bit)),
        unorderedEquals(['Adrix and Nev, Twincasters', 'Aesi, Tyrant of Gyre Strait', 'Sol Ring']));
    expect(await names(const SearchQuery(setCode: 'fbb')), ['Lightning Bolt']);
    expect(await names(const SearchQuery(format: 'modern')), isNot(contains('Sol Ring')));
    // Ogni parola (anche come prefisso) deve comparire nel testo, in qualsiasi ordine.
    final countering = await names(const SearchQuery(textRules: [TextRule('counter target spell')]));
    expect(countering, contains('Counterspell'));
    expect(countering, isNot(contains('Lightning Bolt')));
    expect(await names(const SearchQuery(textRules: [TextRule('neutralizza magia')])), ['Counterspell']);
    final cheap = await names(const SearchQuery(priceMaxCents: 100, sort: SearchSort.priceAsc));
    expect(cheap.first, 'Bonecrusher Giant // Stomp');
  });

  group('ricerca avanzata', () {
    test('testo: frase esatta, E / O tra condizioni, esclusione', () async {
      // Frase esatta: le parole devono essere consecutive.
      expect(await names(const SearchQuery(textRules: [TextRule('"target spell"')])), contains('Counterspell'));
      expect(await names(const SearchQuery(textRules: [TextRule('"spell target"')])), isEmpty);

      const counter = TextRule('counter target');
      const damage = TextRule('"deals 3 damage"');
      final both = await names(const SearchQuery(textRules: [counter, damage]));
      expect(both, isEmpty);
      final either = await names(const SearchQuery(textRules: [counter, damage], textMode: MatchMode.any));
      expect(either, containsAll(['Counterspell', 'Lightning Bolt']));

      final notCounter = await names(const SearchQuery(textRules: [TextRule('counter', exclude: true)]));
      expect(notCounter, isNot(contains('Counterspell')));
      expect(notCounter, contains('Sol Ring'));
      // Condizioni vuote o solo punteggiatura vengono ignorate.
      expect(await repo.count(const SearchQuery(textRules: [TextRule('  '), TextRule('"')])), 9);
    });

    test('tipi: tutti / almeno uno / esclusi; sottotipi alternativi', () async {
      final anyOf = SearchQuery(types: CardType.artifact.bit | CardType.sorcery.bit, typeMode: MatchMode.any);
      expect(await names(anyOf), contains('Sol Ring'));
      expect(await names(SearchQuery(types: CardType.artifact.bit | CardType.sorcery.bit)), isEmpty);
      final noInstants = await names(SearchQuery(excludedTypes: CardType.instant.bit));
      expect(noInstants, isNot(contains('Counterspell')));
      expect(noInstants, contains('Sol Ring'));
      expect(await names(const SearchQuery(subtype: 'giant, wizard')),
          containsAll(['Bonecrusher Giant // Stomp', 'Delver of Secrets // Insectile Aberration']));
    });

    test('forza e costituzione (anche sulle facce)', () async {
      // Bonecrusher Giant 4/3; Delver 1/1 (retro 3/2).
      expect(await names(const SearchQuery(powerMin: 4, toughnessMax: 3)), contains('Bonecrusher Giant // Stomp'));
      expect(await names(const SearchQuery(powerMin: 3, powerMax: 3)), contains('Delver of Secrets // Insectile Aberration'));
      expect(await names(const SearchQuery(powerMin: 1)), isNot(contains('Sol Ring')));
    });

    test('espressione FTS del testo', () {
      expect(CardSearchRepository.ftsTextExpression('draw "a card"'), '"draw"* AND "a card"');
      expect(CardSearchRepository.ftsTextExpression(' , '), isNull);
    });
  });

  test('con filtro set mostra la stampa di quel set', () async {
    final result = await repo.page(const SearchQuery(setCode: 'fbb'), 0);
    final printing = await (db.select(db.printings)..where((p) => p.id.equals(result.single.printingId))).getSingle();
    expect(printing.setCode, 'fbb');
  });

  test('nomi italiani e ordinamento per nome', () async {
    final result = await repo.page(const SearchQuery(italian: true, sort: SearchSort.name), 0);
    final sol = result.firstWhere((c) => c.name == 'Sol Ring');
    expect(sol.displayName(italian: true), 'Anello Solare');
    expect(sol.displayName(italian: false), 'Sol Ring');
    // Tipo tradotto e oracle_uuid (per contare le copie nel mazzo e in collezione).
    final bolt = result.firstWhere((c) => c.name == 'Lightning Bolt');
    final tr = await (db.select(db.cardTranslations)..where((t) => t.oracleId.equals(bolt.oracleId))).getSingle();
    expect(bolt.typeLineIt, tr.typeLine);
    expect(bolt.displayType(italian: true), tr.typeLine ?? 'Instant');
    expect(bolt.displayType(italian: false), 'Instant');
    final oracle = await (db.select(db.oracleCards)..where((o) => o.id.equals(bolt.oracleId))).getSingle();
    expect(bolt.oracleUuid, oracle.oracleUuid);
  });

  test('scheda carta: facce, traduzioni e stampe', () async {
    final delver = (await repo.page(const SearchQuery(text: 'delver'), 0)).single;
    final detail = await db.cardDetail(delver.oracleId);
    expect(detail.faces.map((f) => f.face.name), ['Delver of Secrets', 'Insectile Aberration']);
    expect(detail.faces.last.translation?.name, 'Insetto Aberrante');
    expect(detail.translation?.name, 'Scopritore di Segreti // Insetto Aberrante');
    expect(detail.printings, isNotEmpty);
    expect(detail.printingById(null).printing.id, detail.card.defaultPrintingId);
  });

  test('i formati Dart sono allineati alla pipeline', () {
    final python = File('pipeline/mtgcatalog/constants.py').readAsStringSync();
    final block = RegExp(r'FORMATS = \[(.*?)\]', dotAll: true).firstMatch(python)!.group(1)!;
    final formats = RegExp(r'"(\w+)"').allMatches(block).map((m) => m.group(1)).toList();
    expect(kFormats, formats);
  });
}
