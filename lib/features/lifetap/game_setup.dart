import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/user/user_database.dart';
import '../../core/providers.dart';
import 'game_controller.dart';
import 'model/game_state.dart';

/// Configurazione di una partita: quanti giocatori, punti vita, opzioni e chi siede a
/// ogni posto (profilo e mazzo; null = ospite). L'ultima usata è salvata nelle preferenze,
/// così dalla Home si riparte con un tocco.
class GameSetup {
  const GameSetup({
    this.players = 4,
    this.life = 40,
    this.commanderDamage = true,
    this.turnTracking = true,
    this.seats = const [],
  });

  final int players;
  final int life;
  final bool commanderDamage;
  final bool turnTracking;
  final List<({int playerId, int? deckId})?> seats;

  GameSetup withSeats(List<({int playerId, int? deckId})?> seats) => GameSetup(
        players: players,
        life: life,
        commanderDamage: commanderDamage,
        turnTracking: turnTracking,
        seats: seats,
      );

  /// Posti scambiati (come in partita).
  GameSetup swapSeats(int i, int j) {
    final list = [for (var k = 0; k < players; k++) seats.elementAtOrNull(k)];
    if (i >= list.length || j >= list.length) return this;
    final tmp = list[i];
    list[i] = list[j];
    list[j] = tmp;
    return withSeats(list);
  }

  /// Mazzo cambiato al posto [index], se lì siede ancora [playerId].
  GameSetup withDeck(int index, int playerId, int? deckId) {
    final seat = seats.elementAtOrNull(index);
    if (seat == null || seat.playerId != playerId) return this;
    return withSeats([for (final (k, s) in seats.indexed) k == index ? (playerId: playerId, deckId: deckId) : s]);
  }

  Map<String, Object?> toJson() => {
        'players': players,
        'life': life,
        'cmd': commanderDamage,
        'turns': turnTracking,
        'seats': [for (final s in seats) s == null ? null : {'player': s.playerId, 'deck': s.deckId}],
      };

  factory GameSetup.fromJson(Map<String, Object?> json) => GameSetup(
        players: json['players'] as int? ?? 4,
        life: json['life'] as int? ?? 40,
        commanderDamage: json['cmd'] as bool? ?? true,
        turnTracking: json['turns'] as bool? ?? true,
        seats: [
          for (final s in (json['seats'] as List? ?? const []))
            s is Map ? (playerId: s['player'] as int, deckId: s['deck'] as int?) : null,
        ],
      );
}

/// Ultima configurazione usata (null = mai giocato).
final lastGameSetupProvider = NotifierProvider<LastGameSetup, GameSetup?>(LastGameSetup.new);

class LastGameSetup extends Notifier<GameSetup?> {
  static const _key = 'lifetap.last_setup';

  @override
  GameSetup? build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    if (saved == null) return null;
    try {
      return GameSetup.fromJson(jsonDecode(saved) as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }

  /// Riporta nella configurazione salvata le modifiche fatte in partita (posti, mazzi),
  /// così "Nuova partita" riparte dal tavolo com'è adesso.
  Future<void> amend(GameSetup Function(GameSetup setup) change, {required int players}) async {
    final setup = state;
    if (setup == null || setup.players != players) return;
    await save(change(setup));
  }

  Future<void> save(GameSetup setup) async {
    state = setup;
    await ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(setup.toJson()));
  }
}

/// Profili e mazzi della configurazione letti dal database (quelli eliminati diventano ospiti
/// o "nessun mazzo").
Future<List<({Player player, PlayerDeck? deck})?>> resolveSeats(UserDatabase db, GameSetup setup) async {
  final ids = [for (final s in setup.seats) ?s?.playerId];
  final deckIds = [for (final s in setup.seats) ?s?.deckId];
  final players = {for (final p in await db.playersByIds(ids)) p.id: p};
  final decks = {for (final d in await db.playerDecksByIds(deckIds)) d.id: d};
  return [
    for (final s in setup.seats)
      if (s == null || players[s.playerId] == null)
        null
      else
        (player: players[s.playerId]!, deck: decks[s.deckId]?.playerId == s.playerId ? decks[s.deckId] : null),
  ];
}

/// Avvia una partita con la configurazione indicata e la ricorda come ultima usata.
Future<void> launchGame(WidgetRef ref, GameSetup setup, {required String Function(int index) defaultName}) async {
  final db = ref.read(userDatabaseProvider);
  final resolved = await resolveSeats(db, setup);
  final seats = <SeatSetup?>[
    for (var i = 0; i < setup.players; i++)
      switch (resolved.elementAtOrNull(i)) {
        null => null,
        final seat => (
            name: seat.player.name,
            colorIndex: seat.player.colorIndex,
            look: SeatLook(
              profileId: seat.player.id,
              photoFile: seat.player.photoFile,
              playerDeckId: seat.deck?.id,
              deckName: seat.deck?.name,
              artUuid: seat.deck?.scryfallUuid,
              partnerArtUuid: seat.deck?.scryfallUuid == null ? null : seat.deck?.partnerScryfallUuid,
              artFile: seat.deck?.imageFile,
            ),
          ),
      },
  ];
  for (final seat in resolved.take(setup.players)) {
    if (seat?.deck != null) await db.markPlayerDeckUsed(seat!.deck!.id);
  }
  ref.read(gameProvider.notifier).start(GameState.newGame(
        playerCount: setup.players,
        startingLife: setup.life,
        commanderDamage: setup.commanderDamage,
        defaultName: defaultName,
        seats: seats,
        turnTracking: setup.turnTracking,
      ));
  await ref.read(lastGameSetupProvider.notifier).save(setup);
}
