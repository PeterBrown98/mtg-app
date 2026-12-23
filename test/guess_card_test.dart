import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:mtg_companion/features/cards_search/data/search_query.dart';
import 'package:mtg_companion/features/guess_card/data/guess_logic.dart';
import 'package:mtg_companion/features/guess_card/data/guess_repository.dart';

import 'helpers.dart';

GuessCard card(
  int id, {
  String name = 'X',
  String type = 'Instant',
  double mv = 1,
  int colors = 0,
  String? power,
  String? toughness,
  String? rarity = 'common',
  int? year = 2000,
  int? rank = 100,
}) =>
    GuessCard(
      oracleId: id,
      name: name,
      manaValue: mv,
      typeLine: type,
      colors: colors,
      power: power,
      toughness: toughness,
      rarity: rarity,
      firstYear: year,
      edhrecRank: rank,
    );

Map<GuessAttr, AttrFeedback> fb(GuessCard guess, GuessCard target) =>
    {for (final f in compareCards(guess, target)) f.attr: f};

void main() {
  group('type line', () {
    test('tipi, supertipi e sottotipi della prima faccia', () {
      final elf = card(1, type: 'Legendary Creature — Elf Warrior');
      expect(elf.types, {'Legendary', 'Creature'});
      expect(elf.subtypes, {'Elf', 'Warrior'});
      expect(elf.isCreature, isTrue);
      final dfc = card(2, type: 'Creature — Giant // Instant — Adventure');
      expect(dfc.types, {'Creature'});
      expect(dfc.subtypes, {'Giant'});
      expect(card(3, type: 'Tribal Instant — Elf').types, {'Kindred', 'Instant'});
      expect(card(4, type: 'Artifact').subtypes, isEmpty);
    });
  });

  group('confronto', () {
    test('stessa carta: tutto verde', () {
      final c = card(1, type: 'Creature — Elf', power: '2', toughness: '2', colors: 16);
      expect(compareCards(c, c).every((f) => f.verdict == Verdict.match), isTrue);
    });

    test('colori: uguali, in parte, nessuno', () {
      final target = card(1, colors: 1 | 2); // W U
      expect(fb(card(2, colors: 3), target)[GuessAttr.colors]!.verdict, Verdict.match);
      expect(fb(card(2, colors: 2 | 8), target)[GuessAttr.colors]!.verdict, Verdict.close);
      expect(fb(card(2, colors: 8), target)[GuessAttr.colors]!.verdict, Verdict.miss);
      expect(fb(card(2), card(3))[GuessAttr.colors]!.verdict, Verdict.match); // incolori
    });

    test('valori numerici: vicino entro la soglia, frecce verso la carta nascosta', () {
      final target = card(1, mv: 4, year: 2010, rarity: 'rare');
      final low = fb(card(2, mv: 3, year: 2003, rarity: 'common'), target);
      expect(low[GuessAttr.manaValue], const AttrFeedback(GuessAttr.manaValue, Verdict.close, direction: Direction.higher));
      expect(low[GuessAttr.year], const AttrFeedback(GuessAttr.year, Verdict.miss, direction: Direction.higher));
      expect(low[GuessAttr.rarity], const AttrFeedback(GuessAttr.rarity, Verdict.miss, direction: Direction.higher));
      final high = fb(card(2, mv: 7, year: 2011, rarity: 'mythic'), target);
      expect(high[GuessAttr.manaValue], const AttrFeedback(GuessAttr.manaValue, Verdict.miss, direction: Direction.lower));
      expect(high[GuessAttr.year], const AttrFeedback(GuessAttr.year, Verdict.close, direction: Direction.lower));
      expect(high[GuessAttr.rarity], const AttrFeedback(GuessAttr.rarity, Verdict.close, direction: Direction.lower));
    });

    test('tipi e sottotipi', () {
      final target = card(1, type: 'Legendary Creature — Elf Druid', power: '1', toughness: '1');
      final g = fb(card(2, type: 'Creature — Elf Warrior', power: '1', toughness: '1'), target);
      expect(g[GuessAttr.types]!.verdict, Verdict.close);
      expect(g[GuessAttr.subtypes]!.verdict, Verdict.close);
      // Solo il supertipo in comune non basta per il giallo.
      expect(fb(card(3, type: 'Legendary Artifact'), target)[GuessAttr.types]!.verdict, Verdict.miss);
      expect(fb(card(4, type: 'Instant'), card(5, type: 'Sorcery'))[GuessAttr.subtypes]!.verdict, Verdict.match);
    });

    test('forza/costituzione', () {
      final target = card(1, type: 'Creature — Elf', power: '3', toughness: '2');
      expect(
        fb(card(2, type: 'Creature — Elf', power: '2', toughness: '3'), target)[GuessAttr.powerToughness],
        const AttrFeedback(GuessAttr.powerToughness, Verdict.close,
            direction: Direction.higher, direction2: Direction.lower),
      );
      expect(fb(card(3), target)[GuessAttr.powerToughness]!.verdict, Verdict.miss);
      expect(fb(card(3), card(4))[GuessAttr.powerToughness]!.verdict, Verdict.match);
      expect(
        fb(card(5, type: 'Creature — Elf', power: '*', toughness: '5'), target)[GuessAttr.powerToughness],
        const AttrFeedback(GuessAttr.powerToughness, Verdict.miss, direction2: Direction.lower),
      );
    });

    test('popolarità: numero più basso = più giocata', () {
      final target = card(1, rank: 1000);
      expect(fb(card(2, rank: 1080), target)[GuessAttr.popularity],
          const AttrFeedback(GuessAttr.popularity, Verdict.close, direction: Direction.lower));
      expect(fb(card(2, rank: 50), target)[GuessAttr.popularity],
          const AttrFeedback(GuessAttr.popularity, Verdict.miss, direction: Direction.higher));
      expect(fb(card(2, rank: null), target)[GuessAttr.popularity]!.verdict, Verdict.none);
    });
  });

  test('il nome è nascosto nel testo (anche facce e nome breve)', () {
    const aesi = GuessCard(
      oracleId: 1,
      name: 'Aesi, Tyrant of Gyre Strait',
      manaValue: 6,
      typeLine: 'Legendary Creature',
      colors: 18,
    );
    expect(maskCardName('Whenever Aesi, Tyrant of Gyre Strait attacks, Aesi draws.', aesi), 'Whenever ~ attacks, ~ draws.');
    const fire = GuessCard(
      oracleId: 2,
      name: 'Fire // Ice',
      faceNames: ['Fire', 'Ice'],
      manaValue: 4,
      typeLine: 'Instant // Instant',
      colors: 10,
    );
    expect(maskCardName('Cast fire. ICE taps.', fire), 'Cast ~. ~ taps.');
  });

  group('partita', () {
    final target = card(9, name: 'Target');
    test('vittoria, sconfitta per tentativi, resa', () {
      var s = GuessSession(target: target, maxAttempts: 3);
      expect(s.status, GuessStatus.playing);
      s = s.copyWith(guesses: [card(1), target]);
      expect((s.status, s.misses), (GuessStatus.won, 1));
      s = GuessSession(target: target, maxAttempts: 2).copyWith(guesses: [card(1), card(2)]);
      expect(s.status, GuessStatus.lost);
      expect(GuessSession(target: target).copyWith(gaveUp: true).status, GuessStatus.lost);
      expect(GuessSession(target: target).copyWith(guesses: List.generate(40, card)).status, GuessStatus.playing);
    });

    test('aiuti ogni N errori e sfocatura decrescente', () {
      final base = GuessSession(target: target, hintEvery: 3);
      GuessSession after(int misses) => base.copyWith(guesses: [for (var i = 0; i < misses; i++) card(i)]);
      expect((after(2).hintsUnlocked, after(2).missesToNextHint, after(2).artBlur), (0, 1, 0.0));
      expect(after(3).hasHint(GuessHint.art), isTrue);
      expect(after(3).hasHint(GuessHint.manaCost), isFalse);
      expect(after(4).artBlur, lessThan(after(3).artBlur));
      expect((after(12).hintsUnlocked, after(12).missesToNextHint), (4, null));
      expect(after(30).hintsUnlocked, 4);
      expect(GuessSession(target: target, hintEvery: 0).copyWith(guesses: List.generate(9, card)).hintsUnlocked, 0);
    });

    test('statistiche e salvataggio', () {
      var st = const GuessStats();
      st = st.record(won: true, attempts: 4).record(won: true, attempts: 4).record(won: false, attempts: 15);
      st = st.record(won: true, attempts: 2);
      expect((st.played, st.won, st.lost, st.streak, st.bestStreak), (4, 3, 1, 1, 2));
      expect(st.distribution, {4: 2, 2: 1});
      final back = GuessStats.fromJson(st.toJson());
      expect((back.played, back.bestStreak), (4, 2));
      expect(back.distribution, {4: 2, 2: 1});

      const settings = GuessSettings(poolSize: null, minYear: 2015, format: 'commander', maxAttempts: null);
      expect(GuessSettings.fromJson(settings.toJson()), settings);
      expect(GuessSettings.fromJson(const {}), const GuessSettings());
      expect((const GuessSettings().poolSize, const GuessSettings().maxAttempts), (2000, 15));
    });
  });

  group('catalogo', () {
    late CatalogDatabase db;
    late GuessRepository repo;
    setUpAll(() {
      db = CatalogDatabase.open(sampleCatalogDb);
      repo = GuessRepository(db, random: Random(1));
    });
    tearDownAll(() => db.close());

    Future<Set<String>> names(GuessSettings s) async =>
        {for (final c in (await repo.cards(await repo.poolIds(s))).values) c.name};

    test('gruppo: le più giocate, anni, formato, colori, tipi', () async {
      final top3 = await repo.poolIds(const GuessSettings(poolSize: 3));
      expect((await repo.cards(top3)).values.map((c) => c.name).toSet(), {'Sol Ring', 'Counterspell', 'Lightning Bolt'});
      expect(await names(const GuessSettings(poolSize: 3, minYear: 2020)), {'Sol Ring', 'Counterspell', 'Valakut Awakening // Valakut Stoneforge'});
      expect(await names(const GuessSettings(poolSize: null, maxYear: 2005)), {'Lightning Bolt', 'Fire // Ice'});
      expect(await names(const GuessSettings(poolSize: null, colors: GuessSettings.kColorless)), {'Sol Ring'});
      // Al massimo rosso: niente carte blu o multicolore con il blu.
      expect(await names(const GuessSettings(poolSize: null, colors: 8)),
          {'Lightning Bolt', 'Bonecrusher Giant // Stomp', 'Valakut Awakening // Valakut Stoneforge'});
      final creatures = await names(GuessSettings(poolSize: null, types: CardType.creature.bit));
      expect(creatures, hasLength(4));
      expect(await repo.poolIds(const GuessSettings(minYear: 2030)), isEmpty);
      expect(await repo.randomCard(const GuessSettings(minYear: 2030)), isNull);
    });

    test('carta con tutte le caratteristiche', () async {
      final all = await repo.cards(await repo.poolIds(const GuessSettings(poolSize: null)));
      final bonecrusher = all.values.firstWhere((c) => c.name.startsWith('Bonecrusher'));
      expect((bonecrusher.power, bonecrusher.toughness, bonecrusher.rarity, bonecrusher.firstYear), ('4', '3', 'rare', 2019));
      expect(bonecrusher.faceNames, containsAll(['Bonecrusher Giant', 'Stomp']));
      expect(bonecrusher.text, contains('//'));
      expect(bonecrusher.scryfallUuid, isNotNull);
      final bolt = all.values.firstWhere((c) => c.name == 'Lightning Bolt');
      expect(bolt.edhrecRank, 160);
      expect(bolt.nameIt, 'Fulmine');
      final picked = await repo.randomCard(const GuessSettings());
      expect(all.keys, contains(picked!.oracleId));
    });
  });
}
