import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/user/user_database.dart';
import 'package:mtg_companion/features/lifetap/model/game_state.dart';
import 'package:mtg_companion/features/lifetap/reactions/reaction_engine.dart';
import 'package:mtg_companion/features/players/data/moments.dart';

GameState game({int players = 4, bool turns = false}) => GameState.newGame(
      playerCount: players,
      startingLife: 40,
      commanderDamage: true,
      defaultName: (i) => 'P$i',
      turnTracking: turns,
    );

Player profile(int id) => Player(
      id: id,
      name: 'Giocatore $id',
      colorIndex: id,
      ttsPitch: 1,
      ttsRate: 0.5,
      createdAt: DateTime(2026),
    );

var _nextId = 1;
PlayerMedia phrase(int player, List<Moment> moments, {int? target}) => PlayerMedia(
      id: _nextId++,
      playerId: player,
      kind: PlayerMediaKind.phrase,
      body: 'frase ${_nextId - 1}',
      targetPlayerId: target,
      moments: [for (final m in moments) m.name],
      createdAt: DateTime(2026),
    );

PlayerMedia image(int player, Mood mood) => PlayerMedia(
      id: _nextId++,
      playerId: player,
      kind: PlayerMediaKind.image,
      file: 'img${_nextId - 1}.jpg',
      mood: mood,
      moments: const [],
      createdAt: DateTime(2026),
    );

/// Random con valori fissi: i tiri di dado si leggono in ordine da [rolls] (poi [roll]).
class FixedRandom implements Random {
  FixedRandom({this.roll = 0, this.index = 0, List<double> rolls = const []}) : _rolls = [...rolls];
  final double roll;
  final int index;
  final List<double> _rolls;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => _rolls.isEmpty ? roll : _rolls.removeAt(0);

  @override
  int nextInt(int max) => index.clamp(0, max - 1);
}

void main() {
  group('segna-turno', () {
    test('passa al prossimo in senso orario saltando gli eliminati; il turno aumenta al giro', () {
      var g = game(turns: true).setActivePlayer(2);
      expect((g.activePlayerId, g.turn), (2, 1));
      g = g.passTurn();
      expect((g.activePlayerId, g.turn), (3, 1));
      g = g.passTurn();
      expect((g.activePlayerId, g.turn), (0, 1), reason: 'il giro parte da chi inizia, non dal posto 0');
      g = g.passTurn();
      expect((g.activePlayerId, g.turn), (1, 1));
      g = g.passTurn();
      expect((g.activePlayerId, g.turn), (2, 2));
      g = g.changeLife(0, -40).passTurn().passTurn();
      expect((g.activePlayerId, g.turn), (1, 2), reason: 'salta gli eliminati');
      g = g.changeLife(2, -40).passTurn();
      expect((g.activePlayerId, g.turn), (3, 3), reason: 'chi ha iniziato è eliminato: il giro si chiude superandolo');
    });

    test('scambio di posti: i giocatori si spostano e il turno segue i posti', () {
      var g = game(turns: true).changeLife(1, -5).setActivePlayer(0).swapSeats(1, 3);
      expect([for (final p in g.players) p.id], [0, 3, 2, 1]);
      expect(g.player(1).life, g.startingLife - 5);
      g = g.passTurn();
      expect(g.activePlayerId, 3);
      final look = g.setLook(2, const SeatLook(profileId: 4).withDeck(deckName: 'Krenko', artUuid: 'k'));
      expect((look.player(2).look.profileId, look.player(2).look.deckName), (4, 'Krenko'));
    });

    test('nel primo giro si può correggere chi inizia', () {
      var g = game(turns: true).setActivePlayer(0).setActivePlayer(2);
      expect((g.firstPlayerId, g.turn), (2, 1));
      g = g.passTurn().setActivePlayer(0);
      expect((g.firstPlayerId, g.activePlayerId), (2, 0));
    });

    test('aspetto del posto e turno sopravvivono al salvataggio', () {
      final g = GameState.newGame(
        playerCount: 2,
        startingLife: 20,
        commanderDamage: false,
        defaultName: (i) => 'P$i',
        turnTracking: true,
        seats: [
          (name: 'Marco', colorIndex: 5, look: const SeatLook(profileId: 7, artUuid: 'u', deckName: 'Atraxa')),
          null,
        ],
      ).setActivePlayer(1);
      final back = GameState.fromJson(g.toJson());
      expect(back.toJson(), g.toJson());
      expect((back.player(0).name, back.player(0).look.profileId, back.player(1).name), ('Marco', 7, 'P1'));
      expect(back.restart().player(0).look.artUuid, 'u');
    });
  });

  group('riconoscimento dei momenti', () {
    final detector = GameEventDetector();
    setUp(detector.reset);

    test('danni da comandante: chi colpisce e chi subisce, senza "danni" generici in più', () {
      final start = game();
      final now = start.changeCommanderDamage(2, 0, 5);
      expect(detector.settled(start, now, nearDeathThreshold: 15), [
        const Actor(0, Moment.commanderDealt, other: 2),
        const Actor(2, Moment.commanderTaken, other: 0),
      ]);
    });

    test('danni normali col segna-turno: attribuiti a chi è di turno, a ogni avversario colpito', () {
      final start = game(turns: true).setActivePlayer(1);
      final now = start.changeLife(0, -1).changeLife(2, -1).changeLife(3, -1);
      final actors = detector.settled(start, now, nearDeathThreshold: 15);
      expect(actors, containsAll([
        const Actor(1, Moment.damageDealt, other: 0),
        const Actor(1, Moment.damageDealt, other: 2),
        const Actor(0, Moment.damageTaken, other: 1),
        const Actor(3, Moment.damageTaken, other: 1),
      ]));
      expect(actors.length, 6);
    });

    test('senza segna-turno, o se perde vita chi è di turno, i danni non hanno autore', () {
      var start = game();
      expect(detector.settled(start, start.changeLife(0, -3), nearDeathThreshold: 15), [
        const Actor(0, Moment.damageTaken),
      ]);
      start = game(turns: true).setActivePlayer(0);
      expect(detector.settled(start, start.changeLife(0, -2), nearDeathThreshold: 15), [
        const Actor(0, Moment.damageTaken),
      ]);
    });

    test('anche 1 punto conta; vita recuperata', () {
      final start = game();
      expect(detector.settled(start, start.changeLife(1, 1), nearDeathThreshold: 15), [
        const Actor(1, Moment.lifeGained),
      ]);
      // +2 e -2 nello stesso colpo si annullano.
      expect(detector.settled(start, start.changeLife(1, 2).changeLife(1, -2), nearDeathThreshold: 15), isEmpty);
    });

    test('vicino alla morte una sola volta', () {
      final start = game().changeLife(0, -20);
      final now = start.changeLife(0, -6);
      expect(detector.settled(start, now, nearDeathThreshold: 15), contains(const Actor(0, Moment.nearDeath)));
      final healed = now.changeLife(0, 5);
      expect(
        detector.settled(healed, healed.changeLife(0, -5), nearDeathThreshold: 15),
        isNot(contains(const Actor(0, Moment.nearDeath))),
      );
    });

    test('eliminazione con autore e vittoria', () {
      final start = game(players: 2, turns: true).setActivePlayer(0);
      final now = start.changeLife(1, -40);
      final actors = detector.settled(start, now, nearDeathThreshold: 15);
      expect(actors, containsAll([
        const Actor(1, Moment.eliminated, other: 0),
        const Actor(0, Moment.eliminates, other: 1),
        const Actor(0, Moment.victory),
      ]));
    });

    test('21 danni da comandante: elimina chi ha il comandante', () {
      final start = game().changeCommanderDamage(3, 2, 15);
      final now = start.changeCommanderDamage(3, 2, 6);
      expect(detector.settled(start, now, nearDeathThreshold: 15), containsAll([
        const Actor(3, Moment.eliminated, other: 2),
        const Actor(2, Moment.eliminates, other: 3),
      ]));
    });

    test('immediati: monarca, inizio turno', () {
      final before = game(turns: true);
      expect(detector.immediate(before, before.setMonarch(1)), [const Actor(1, Moment.monarch)]);
      expect(detector.immediate(before, before.setActivePlayer(2)), [const Actor(2, Moment.turnStart)]);
    });
  });

  group('scelta della reazione', () {
    final now = DateTime(2026, 1, 1, 20);
    const settings = ReactionSettings();
    const hit = [Actor(0, Moment.damageDealt, other: 1), Actor(1, Moment.damageTaken, other: 0)];

    test('un solo audio: entrambi superano il tiro, entrambe le facce, parla uno solo', () {
      final seats = {
        0: SeatContent(profile: profile(10), media: [phrase(10, [Moment.damageDealt]), image(10, Mood.positive)]),
        1: SeatContent(profile: profile(11), media: [phrase(11, [Moment.damageTaken]), image(11, Mood.negative)]),
      };
      final r = ReactionPicker(FixedRandom()).pick(hit, seats, settings, now: now)!;
      expect(r.faces.keys, unorderedEquals([0, 1]));
      expect(r.faces[0]!.imageFile, seats[0]!.images.single.file);
      expect(r.faces[1]!.imageFile, seats[1]!.images.single.file);
      expect(r.speaker, isNotNull);
      expect(r.phrase!.playerId, r.speaker == 0 ? 10 : 11);
    });

    test('solo chi supera il tiro compare', () {
      final seats = {
        0: SeatContent(profile: profile(10), media: [phrase(10, [Moment.damageDealt])]),
        1: SeatContent(profile: profile(11), media: [phrase(11, [Moment.damageTaken])]),
      };
      final r = ReactionPicker(FixedRandom(rolls: [0.9, 0.1])).pick(hit, seats, settings, now: now)!;
      expect(r.faces.keys, [1]);
      expect(r.speaker, 1);
      expect(ReactionPicker(FixedRandom(roll: 0.9)).pick(hit, seats, settings, now: now), isNull);
    });

    test('immagini per categoria: chi non ha niente per il momento non compare', () {
      final seats = {
        0: SeatContent(profile: profile(10), media: [image(10, Mood.negative)]),
        1: SeatContent(profile: profile(11), media: [phrase(11, [Moment.damageTaken])]),
      };
      final r = ReactionPicker(FixedRandom()).pick(hit, seats, settings, now: now)!;
      // Il giocatore 0 ha solo immagini negative: per "fa danni" non ha niente.
      expect(r.faces.keys, [1]);
      expect((r.speaker, r.faces[1]!.imageFile), (1, null));
    });

    test('frase con bersaglio: solo contro quel giocatore, ha la precedenza e il tiro è più facile', () {
      final seats = {
        0: SeatContent(profile: profile(10), media: [
          phrase(10, [Moment.damageDealt]),
          phrase(10, [Moment.damageDealt], target: 11),
          phrase(10, [Moment.damageDealt], target: 99),
        ]),
        1: SeatContent(profile: profile(11), media: [phrase(11, [Moment.damageTaken])]),
      };
      final targeted = seats[0]!.phrases[1];
      // 0,5 supera 1/3 ma non 1-(2/3)² ≈ 0,56: passa solo chi ha la frase con bersaglio.
      final r = ReactionPicker(FixedRandom(roll: 0.5)).pick(hit, seats, settings, now: now)!;
      expect((r.speaker, r.phrase), (0, targeted));
      // Entrambi superano il tiro: parla comunque chi ha la frase con bersaglio.
      final r2 = ReactionPicker(FixedRandom(index: 1)).pick(hit, seats, settings, now: now)!;
      expect((r2.faces.length, r2.speaker, r2.phrase), (2, 0, targeted));
      // Contro un altro giocatore la frase con bersaglio non parte.
      final other = {...seats, 1: SeatContent(profile: profile(12), media: const [])};
      final r3 = ReactionPicker(FixedRandom()).pick(hit, other, settings, now: now)!;
      expect(r3.phrase, seats[0]!.phrases[0]);
    });

    test('danni a tutti: una faccia per chi supera il tiro, una sola frase', () {
      const all = [
        Actor(0, Moment.damageDealt, other: 1),
        Actor(0, Moment.damageDealt, other: 2),
        Actor(1, Moment.damageTaken, other: 0),
        Actor(2, Moment.damageTaken, other: 0),
      ];
      final seats = {
        for (final s in [0, 1, 2])
          s: SeatContent(profile: profile(10 + s), media: [
            phrase(10 + s, [Moment.any]),
            image(10 + s, s == 0 ? Mood.positive : Mood.negative),
          ]),
      };
      final r = ReactionPicker(FixedRandom()).pick(all, seats, settings, now: now)!;
      expect(r.faces.length, 3);
      expect(r.phrase, isNotNull);
      expect(r.faces[r.speaker]!.profile.id, r.phrase!.playerId);
    });

    test('precedenza del momento: eliminazione batte i danni; speciali sempre', () {
      final seats = {
        0: SeatContent(profile: profile(10), media: [phrase(10, [Moment.damageDealt]), phrase(10, [Moment.eliminates])]),
      };
      const actors = [Actor(0, Moment.damageDealt, other: 1), Actor(0, Moment.eliminates, other: 1)];
      final r = ReactionPicker(FixedRandom(roll: 0.99)).pick(actors, seats, settings, now: now)!;
      expect((r.faces[0]!.moment, r.phrase), (Moment.eliminates, seats[0]!.phrases[1]));
    });

    test('pausa minima, occupato, spente', () {
      final seats = {0: SeatContent(profile: profile(10), media: [phrase(10, [Moment.damageDealt])])};
      final picker = ReactionPicker(FixedRandom());
      expect(picker.pick(hit, seats, settings, now: now), isNotNull);
      expect(picker.pick(hit, seats, settings, now: now.add(const Duration(seconds: 5))), isNull);
      expect(picker.pick(hit, seats, settings, now: now.add(const Duration(seconds: 30))), isNotNull);
      expect(ReactionPicker(FixedRandom()).pick(hit, seats, settings, now: now, busy: true), isNull);
      expect(
        ReactionPicker(FixedRandom()).pick(hit, seats, settings.copyWith(frequency: ReactionFrequency.off), now: now),
        isNull,
      );
    });

    test('frase "Qualsiasi" come jolly e niente ripetizioni', () {
      final seats = {0: SeatContent(profile: profile(10), media: [phrase(10, [Moment.any]), phrase(10, [Moment.any])])};
      final picker = ReactionPicker(FixedRandom());
      final quick = settings.copyWith(cooldownSeconds: 0);
      final a = picker.pick(hit, seats, quick, now: now)!.phrase;
      final b = picker.pick(hit, seats, quick, now: now)!.phrase;
      expect(a, isNot(b));
    });

    test('vecchie chiavi: bigHit diventa "subisce danni"', () {
      expect(Moment.parse('bigHit'), Moment.damageTaken);
      expect(moodFromLegacyMoments(['eliminates', 'any']), Mood.positive);
      expect(moodFromLegacyMoments(['bigHit']), Mood.negative);
      expect(moodFromLegacyMoments(['any']), Mood.neutral);
    });
  });
}
