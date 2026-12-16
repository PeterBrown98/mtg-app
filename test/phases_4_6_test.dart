import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:mtg_companion/core/scryfall/scryfall_links.dart';
import 'package:mtg_companion/features/lifetap/game_screen.dart';
import 'package:mtg_companion/features/lifetap/model/counters.dart';
import 'package:mtg_companion/features/lifetap/model/game_state.dart';
import 'package:mtg_companion/features/market_trends/data/trends_repository.dart';
import 'package:mtg_companion/features/scanner/data/scan_parser.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';

GameState newGame({int players = 4, int life = 40}) =>
    GameState.newGame(playerCount: players, startingLife: life, commanderDamage: true, defaultName: (i) => 'P${i + 1}');

void main() {
  group('partita', () {
    test('vita, contatori e sconfitta per veleno', () {
      var g = newGame().changeLife(0, -7).changeLife(0, 2);
      expect(g.player(0).life, 35);
      g = g.setCounter(1, kPoison, 9);
      expect(g.isDefeated(1), isFalse);
      g = g.setCounter(1, kPoison, 10);
      expect(g.isDefeated(1), isTrue);
      g = g.setCounter(1, kPoison, 0);
      expect(g.player(1).counters, isEmpty);
    });

    test('danni da comandante: tolgono vita, 21 da un solo comandante è letale', () {
      var g = newGame().changeCommanderDamage(2, 0, 15).changeCommanderDamage(2, 1, 10);
      expect(g.player(2).life, 15);
      expect(g.isDefeated(2), isFalse); // 25 totali ma da comandanti diversi
      g = g.changeCommanderDamage(2, 0, 6);
      expect(g.isDefeated(2), isTrue);
      g = g.changeCommanderDamage(2, 0, -50); // non scende sotto zero, la vita torna
      expect(g.player(2).commanderDamage.containsKey(0), isFalse);
      expect(g.player(2).life, 30);
    });

    test('vita a zero, monarca, iniziativa, giorno/notte, ricomincia', () {
      var g = newGame(players: 2, life: 20).changeLife(1, -20).setMonarch(0).setInitiative(1).cycleDayNight();
      expect(g.isDefeated(1), isTrue);
      expect((g.monarchId, g.initiativeId, g.dayNight), (0, 1, DayNight.day));
      expect(g.cycleDayNight().dayNight, DayNight.night);
      final r = g.rename(0, 'Pietro').restart();
      expect(r.players.map((p) => (p.name, p.life)), [('Pietro', 20), ('P2', 20)]);
      expect(r.monarchId, isNull);
    });

    test('serializzazione JSON', () {
      final g = newGame(players: 3)
          .changeLife(0, -3)
          .setCounter(1, 'energy', 4)
          .changeCommanderDamage(2, 1, 5)
          .setMonarch(1)
          .cycleDayNight();
      final back = GameState.fromJson(g.toJson());
      expect(back.toJson(), g.toJson());
    });

    test('ogni layout contiene tutti i giocatori una sola volta', () {
      for (var n = 2; n <= 6; n++) {
        final indices = layoutPlayerIndices(tableLayoutFor(n))..sort();
        expect(indices, List.generate(n, (i) => i), reason: '$n giocatori');
      }
    });
  });

  group('scanner', () {
    test('frame moderno: numero sopra, set e lingua sotto', () {
      final c = parseScanText(['Sol Ring', 'Artifact', '{T}: Add {C}{C}.', 'U 0410', 'CMM • EN', 'Illus. Mike Bierek']);
      expect((c.setCode, c.collectorNumber, c.title), ('cmm', '410', 'Sol Ring'));
    });

    test('frame 2015-2022: "123/274 R" e "M20 · IT"', () {
      final c = parseScanText(['Fulmine', 'Istantaneo', '152/280 C', 'M20 · IT  Christopher Moeller']);
      expect((c.setCode, c.collectorNumber), ('m20', '152'));
      expect(c.title, 'Fulmine');
    });

    test("errori tipici dell'OCR: O al posto di 0 e codice con cifre lette come lettere", () {
      final c = parseScanText(['Fulmine', 'Istantaneo', '152/28O C', 'M2O • IT']);
      expect(c.pairs, contains(('m20', '152')));
      final d = parseScanText(['Sol Ring', 'R O41O', 'CMM * EN']);
      expect(d.pairs.first, ('cmm', '410'));
    });

    test('carta vecchia: solo il nome', () {
      final c = parseScanText(['Counterspell 2', 'Instant', 'Counter target spell.']);
      expect(c.hasSetNumber, isFalse);
      expect(c.title, 'Counterspell');
    });
  });

  test('slug EDHREC dei comandanti', () {
    expect(edhrecSlug("Atraxa, Praetors' Voice"), 'atraxa-praetors-voice');
    expect(edhrecSlug('Delver of Secrets // Insectile Aberration'), 'delver-of-secrets');
    expect(edhrecSlug('Lim-Dûl the Necromancer'), 'lim-dul-the-necromancer');
    expect(edhrecCommanderUri('Krenko, Mob Boss').toString(), 'https://edhrec.com/commanders/krenko-mob-boss');
  });

  test('trend: rialzi e ribassi per percentuale e valore assoluto', () async {
    final dir = await tempDir();
    addTearDown(() => dir.delete(recursive: true));
    final file = await sampleCatalogDb.copy(p.join(dir.path, 'catalog.db'));
    // Copia scrivibile del catalogo di prova con uno storico finto.
    final writable = CatalogDatabase(NativeDatabase(file, enableMigrations: false));
    final prices = {
      for (final r in await writable.customSelect('SELECT id, price_eur_cents FROM printings WHERE price_eur_cents >= 100').get())
        r.read<int>('id'): r.read<int>('price_eur_cents'),
    };
    final ids = prices.keys.toList();
    // Prima carta: raddoppiata in 7 giorni; seconda: dimezzata; terza: +10 € ma solo +5%.
    await writable.customStatement('INSERT INTO price_trends(printing_id, price_7d_cents) VALUES '
        '(${ids[0]}, ${prices[ids[0]]! ~/ 2}), (${ids[1]}, ${prices[ids[1]]! * 2}), (${ids[2]}, ${prices[ids[2]]! - 1})');
    await writable.close();

    final db = CatalogDatabase.open(File(file.path));
    addTearDown(db.close);
    expect(await db.hasTrendData(), isTrue);
    final winners = await db.priceMovers(const TrendQuery(minPriceCents: 100));
    expect(winners.first.printingId, ids[0]);
    expect(winners.first.deltaPercent, closeTo(100, 2));
    final losers = await db.priceMovers(const TrendQuery(direction: TrendDirection.losers, minPriceCents: 100));
    expect(losers.single.printingId, ids[1]);
    final day = await db.priceMovers(const TrendQuery(interval: TrendInterval.day, minPriceCents: 100));
    expect(day, isEmpty);
    final capped = await db.priceMovers(TrendQuery(minPriceCents: 100, maxPriceCents: prices[ids[0]]! - 1));
    expect(capped.map((r) => r.printingId), isNot(contains(ids[0])), reason: 'fuori dalla fascia di prezzo');
    for (final m in TrendMetric.values) {
      final rows = await db.priceMovers(TrendQuery(minPriceCents: 100, metric: m));
      expect(rows.map((r) => r.oracleId).toSet().length, rows.length, reason: 'una stampa per carta');
    }
  });
}
