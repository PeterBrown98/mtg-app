import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/providers.dart';
import 'data/guess_logic.dart';
import 'data/guess_repository.dart';

final guessRepositoryProvider = FutureProvider<GuessRepository>((ref) async {
  final handle = await ref.watch(catalogProvider.future);
  if (handle == null) throw StateError('Catalogo non installato');
  return GuessRepository(handle.db);
});

/// Impostazioni del gioco, salvate nelle preferenze.
final guessSettingsProvider = NotifierProvider<GuessSettingsController, GuessSettings>(GuessSettingsController.new);

class GuessSettingsController extends Notifier<GuessSettings> {
  static const _key = 'guess.settings';

  @override
  GuessSettings build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_key);
    if (raw == null) return const GuessSettings();
    try {
      return GuessSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const GuessSettings();
    }
  }

  Future<void> set(GuessSettings settings) async {
    state = settings;
    await ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(settings.toJson()));
  }
}

/// Numero di carte da cui si pesca con le impostazioni date (mostrato nelle impostazioni).
final guessPoolSizeProvider = FutureProvider.autoDispose.family<int, GuessSettings>((ref, settings) async {
  final repo = await ref.watch(guessRepositoryProvider.future);
  return (await repo.poolIds(settings)).length;
});

/// Statistiche delle partite.
final guessStatsProvider = NotifierProvider<GuessStatsController, GuessStats>(GuessStatsController.new);

class GuessStatsController extends Notifier<GuessStats> {
  static const _key = 'guess.stats';

  @override
  GuessStats build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_key);
    if (raw == null) return const GuessStats();
    try {
      return GuessStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const GuessStats();
    }
  }

  Future<void> record({required bool won, required int attempts}) async {
    state = state.record(won: won, attempts: attempts);
    await ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(state.toJson()));
  }

  Future<void> reset() async {
    state = const GuessStats();
    await ref.read(sharedPreferencesProvider).remove(_key);
  }
}

/// Esito della pesca: partita pronta, oppure nessuna carta con questi filtri.
class GuessGameState {
  const GuessGameState(this.session);
  const GuessGameState.emptyPool() : session = null;
  final GuessSession? session;
}

/// Partita in corso (salvata nelle preferenze: chiudendo l'app si riprende da dove si era).
final guessGameProvider = AsyncNotifierProvider<GuessGameController, GuessGameState>(GuessGameController.new);

class GuessGameController extends AsyncNotifier<GuessGameState> {
  static const _key = 'guess.game';

  @override
  Future<GuessGameState> build() async {
    final repo = await ref.watch(guessRepositoryProvider.future);
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        final targetId = j['target'] as int;
        final guessIds = [for (final g in j['guesses'] as List) g as int];
        final cards = await repo.cards([targetId, ...guessIds]);
        final target = cards[targetId];
        if (target != null) {
          return GuessGameState(GuessSession(
            target: target,
            guesses: [for (final id in guessIds) ?cards[id]],
            gaveUp: j['gaveUp'] as bool? ?? false,
            maxAttempts: j['max'] as int?,
            hintEvery: j['hintEvery'] as int? ?? 3,
          ));
        }
      } catch (_) {
        // Partita salvata illeggibile: se ne inizia una nuova.
      }
    }
    return _draw(repo);
  }

  Future<GuessGameState> _draw(GuessRepository repo, {int? avoid}) async {
    final settings = ref.read(guessSettingsProvider);
    final target = await repo.randomCard(settings, avoid: avoid);
    if (target == null) {
      await ref.read(sharedPreferencesProvider).remove(_key);
      return const GuessGameState.emptyPool();
    }
    final session = GuessSession(target: target, maxAttempts: settings.maxAttempts, hintEvery: settings.hintEvery);
    await _save(session);
    return GuessGameState(session);
  }

  Future<void> _save(GuessSession session) =>
      ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(session.toJson()));

  /// Nuova carta con le impostazioni attuali. Una partita abbandonata a metà conta come persa.
  Future<void> newGame() async {
    final current = state.value?.session;
    if (current != null && !current.finished && current.guesses.isNotEmpty) {
      await ref.read(guessStatsProvider.notifier).record(won: false, attempts: current.guesses.length);
    }
    final repo = await ref.read(guessRepositoryProvider.future);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _draw(repo, avoid: current?.target.oracleId));
  }

  /// Tenta una carta. Ritorna false se non è valido (già tentata o partita finita).
  Future<bool> guess(int oracleId) async {
    final session = state.value?.session;
    if (session == null || session.finished || session.alreadyGuessed(oracleId)) return false;
    final repo = await ref.read(guessRepositoryProvider.future);
    final card = (await repo.cards([oracleId]))[oracleId];
    if (card == null) return false;
    final next = session.copyWith(guesses: [...session.guesses, card]);
    state = AsyncData(GuessGameState(next));
    await _save(next);
    if (next.finished) {
      await ref.read(guessStatsProvider.notifier).record(won: next.won, attempts: next.guesses.length);
    }
    return true;
  }

  Future<void> giveUp() async {
    final session = state.value?.session;
    if (session == null || session.finished) return;
    final next = session.copyWith(gaveUp: true);
    state = AsyncData(GuessGameState(next));
    await _save(next);
    await ref.read(guessStatsProvider.notifier).record(won: false, attempts: next.guesses.length);
  }
}
