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
PlayerMedia phrase(int player, List<Moment> moments, {int? imageId}) => PlayerMedia(
      id: _nextId++,
      playerId: player,
      kind: PlayerMediaKind.phrase,
      body: 'frase ${_nextId - 1}',
      imageId: imageId,
      moments: [for (final m in moments) m.name],
      createdAt: DateTime(2026),
    );

PlayerMedia image(int player, List<Moment> moments) => PlayerMedia(
      id: _nextId++,
      playerId: player,
      kind: PlayerMediaKind.image,
      file: 'img${_nextId - 1}.jpg',
      moments: [for (final m in moments) m.name],
      createdAt: DateTime(2026),
    );

/// Random che restituisce valori fissi (per decidere tiri e scelte nei test).
class FixedRandom implements Random {
  FixedRandom({this.roll = 0, this.index = 0});
  final double roll;
  final int index;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => roll;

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
      g = g.changeLife(0, -40).passTurn();
      expect((g.activePlayerId, g.turn), (1, 2));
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
    test('danni da comandante: un\'occorrenza con attaccante e difensore', () {
      final before = game();
      final after = before.changeCommanderDamage(2, 0, 5);
      final events = GameEventDetector().immediate(before, after);
      expect(events.single.actors, [(0, Moment.commanderDealt), (2, Moment.commanderTaken)]);
    });

    test('colpo grosso e vicino alla morte (una volta sola)', () {
      final detector = GameEventDetector();
      final start = game();
      final hit = start.changeLife(1, -12);
      expect(detector.settled(start, hit, nearDeathThreshold: 10).single.actors, [(1, Moment.bigHit)]);

      final low = hit.changeLife(1, -20); // 8 punti vita
      expect(
        detector.settled(hit, low, nearDeathThreshold: 10).map((o) => o.actors.single.$2),
        [Moment.bigHit, Moment.nearDeath],
      );
      final healed = low.changeLife(1, 5);
      final lowAgain = healed.changeLife(1, -5);
      expect(detector.settled(healed, lowAgain, nearDeathThreshold: 10), isEmpty);
    });

    test('eliminazione con 21 danni da comandante: chi muore e chi elimina', () {
      final start = game().changeCommanderDamage(3, 1, 18);
      final end = start.changeCommanderDamage(3, 1, 3);
      final events = GameEventDetector().settled(start, end, nearDeathThreshold: 10);
      expect(events.single.actors, [(3, Moment.eliminated), (1, Moment.eliminates)]);
      expect(events.single.isSpecial, isTrue);
    });

    test('eliminazione durante il turno di un altro: lo elimina chi è di turno', () {
      final start = game(turns: true).setActivePlayer(2);
      final end = start.changeLife(0, -40);
      final events = GameEventDetector().settled(start, end, nearDeathThreshold: 10);
      expect(events.single.actors, [(0, Moment.eliminated), (2, Moment.eliminates)]);
    });

    test('vittoria quando resta un solo giocatore', () {
      final start = game(players: 2);
      final end = start.changeLife(1, -40);
      final events = GameEventDetector().settled(start, end, nearDeathThreshold: 10);
      expect(events.first.actors, [(0, Moment.victory)]);
    });

    test('monarca e inizio turno', () {
      final before = game(turns: true);
      final after = before.setMonarch(2).setActivePlayer(1);
      final moments = GameEventDetector().immediate(before, after).map((o) => o.actors.single);
      expect(moments, [(2, Moment.monarch), (1, Moment.turnStart)]);
    });
  });

  group('scelta della reazione', () {
    final hit = [
      const Occurrence([(0, Moment.commanderDealt), (2, Moment.commanderTaken)]),
    ];
    const always = ReactionSettings(frequency: ReactionFrequency.always, cooldownSeconds: 20);
    final now = DateTime(2026, 12, 4, 21);

    test('spente: niente; con probabilità: dipende dal tiro', () {
      final seats = {0: SeatContent(profile: profile(1), media: [phrase(1, [Moment.commanderDealt])])};
      expect(ReactionPicker(FixedRandom()).pick(hit, seats, const ReactionSettings(frequency: ReactionFrequency.off), now: now),
          isNull);
      const third = ReactionSettings(frequency: ReactionFrequency.normal);
      expect(ReactionPicker(FixedRandom(roll: 0.5)).pick(hit, seats, third, now: now), isNull);
      expect(ReactionPicker(FixedRandom(roll: 0.1)).pick(hit, seats, third, now: now), isNotNull);
    });

    test('un solo giocatore tra i coinvolti, solo se ha contenuti per quel momento', () {
      // Il difensore non ha niente per "subisce": parla l'attaccante.
      final seats = {
        0: SeatContent(profile: profile(1), media: [phrase(1, [Moment.commanderDealt])]),
        2: SeatContent(profile: profile(2), media: [phrase(2, [Moment.victory])]),
      };
      final r = ReactionPicker(FixedRandom(index: 1)).pick(hit, seats, always, now: now)!;
      expect((r.seat, r.moment), (0, Moment.commanderDealt));
    });

    test('"Qualsiasi" fa da jolly; immagine abbinata alla frase', () {
      final img = image(2, [Moment.bigHit]);
      final seats = {
        2: SeatContent(profile: profile(2), media: [img, phrase(2, [Moment.any], imageId: img.id)]),
      };
      final r = ReactionPicker(FixedRandom()).pick(hit, seats, always, now: now)!;
      expect((r.seat, r.moment, r.imageFile), (2, Moment.commanderTaken, img.file));
    });

    test('pausa minima per i momenti normali, non per quelli speciali; mai mentre un\'altra è in corso', () {
      final seats = {
        0: SeatContent(profile: profile(1), media: [phrase(1, [Moment.any])]),
      };
      final picker = ReactionPicker(FixedRandom());
      expect(picker.pick(hit, seats, always, now: now), isNotNull);
      expect(picker.pick(hit, seats, always, now: now.add(const Duration(seconds: 5))), isNull);
      const death = [Occurrence([(0, Moment.eliminates)])];
      expect(picker.pick(death, seats, always, now: now.add(const Duration(seconds: 5))), isNotNull);
      expect(picker.pick(death, seats, always, now: now.add(const Duration(seconds: 60)), busy: true), isNull);
    });

    test('non ripete la stessa frase due volte di fila', () {
      final a = phrase(1, [Moment.any]);
      final b = phrase(1, [Moment.any]);
      final seats = {0: SeatContent(profile: profile(1), media: [a, b])};
      final picker = ReactionPicker(FixedRandom());
      final first = picker.pick(hit, seats, always, now: now)!.phrase;
      final second = picker.pick(hit, seats, always, now: now.add(const Duration(minutes: 1)))!.phrase;
      expect(first, isNot(second));
    });

    test('soglia "vicino alla morte" automatica', () {
      expect(const ReactionSettings().thresholdFor(40), 10);
      expect(const ReactionSettings().thresholdFor(20), 5);
      expect(const ReactionSettings(nearDeathThreshold: 15).thresholdFor(20), 15);
    });
  });
}
