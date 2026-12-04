import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'model/game_state.dart';

/// Partita in corso (null se nessuna). Sopravvive al cambio di tab ed è salvata nelle
/// preferenze, così riaprendo l'app la partita riprende da dove era.
final gameProvider = NotifierProvider<GameController, GameState?>(GameController.new);

class GameController extends Notifier<GameState?> {
  static const _key = 'lifetap.game';
  static const _undoLimit = 50;

  final _undo = <GameState>[];
  Timer? _saveTimer;

  @override
  GameState? build() {
    ref.onDispose(() => _saveTimer?.cancel());
    final saved = ref.read(sharedPreferencesProvider).getString(_key);
    if (saved == null) return null;
    try {
      return GameState.fromJson(jsonDecode(saved) as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }

  bool get canUndo => _undo.isNotEmpty;

  /// true se l'ultimo cambio di stato è un "annulla" (le reazioni lo ignorano).
  bool get lastActionWasUndo => _lastWasUndo;
  bool _lastWasUndo = false;

  void start(GameState game) {
    _undo.clear();
    _set(game, recordUndo: false);
  }

  void end() {
    _undo.clear();
    state = null;
    _saveTimer?.cancel();
    ref.read(sharedPreferencesProvider).remove(_key);
  }

  void update(GameState Function(GameState game) action) {
    final current = state;
    if (current == null) return;
    _set(action(current));
  }

  void undo() {
    if (_undo.isEmpty) return;
    _lastWasUndo = true;
    _set(_undo.removeLast(), recordUndo: false);
    _lastWasUndo = false;
  }

  void _set(GameState next, {bool recordUndo = true}) {
    final previous = state;
    if (recordUndo && previous != null) {
      _undo.add(previous);
      if (_undo.length > _undoLimit) _undo.removeAt(0);
    }
    state = next;
    // Salvataggio con un piccolo ritardo: i tap rapidi sui punti vita non scrivono ogni volta.
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), () {
      ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(next.toJson()));
    });
  }
}

/// Generatore casuale per dadi, moneta e primo giocatore (sostituibile nei test).
final randomProvider = Provider<Random>((_) => Random.secure());
