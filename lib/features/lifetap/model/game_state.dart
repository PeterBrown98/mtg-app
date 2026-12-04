import 'package:flutter/foundation.dart';

import 'counters.dart';

const int kCommanderDamageLethal = 21;

enum DayNight { day, night }

@immutable
class PlayerState {
  const PlayerState({
    required this.id,
    required this.name,
    required this.colorIndex,
    required this.life,
    this.counters = const {},
    this.commanderDamage = const {},
  });

  final int id;
  final String name;
  final int colorIndex;
  final int life;

  /// Contatori secondari per id di [PlayerCounterDefinition].
  final Map<String, int> counters;

  /// Danni da comandante ricevuti, per id del giocatore che li ha inflitti.
  final Map<int, int> commanderDamage;

  int counter(String id) => counters[id] ?? 0;

  PlayerState copyWith({
    String? name,
    int? colorIndex,
    int? life,
    Map<String, int>? counters,
    Map<int, int>? commanderDamage,
  }) =>
      PlayerState(
        id: id,
        name: name ?? this.name,
        colorIndex: colorIndex ?? this.colorIndex,
        life: life ?? this.life,
        counters: counters ?? this.counters,
        commanderDamage: commanderDamage ?? this.commanderDamage,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'color': colorIndex,
        'life': life,
        'counters': counters,
        'cmd': {for (final e in commanderDamage.entries) '${e.key}': e.value},
      };

  factory PlayerState.fromJson(Map<String, Object?> json) => PlayerState(
        id: json['id'] as int,
        name: json['name'] as String,
        colorIndex: json['color'] as int,
        life: json['life'] as int,
        counters: (json['counters'] as Map? ?? const {}).map((k, v) => MapEntry(k as String, v as int)),
        commanderDamage:
            (json['cmd'] as Map? ?? const {}).map((k, v) => MapEntry(int.parse(k as String), v as int)),
      );
}

/// Stato immutabile di una partita. Ogni azione restituisce un nuovo stato (facile annullare).
@immutable
class GameState {
  const GameState({
    required this.players,
    required this.startingLife,
    required this.commanderDamageEnabled,
    this.monarchId,
    this.initiativeId,
    this.dayNight,
    this.startedAt,
  });

  factory GameState.newGame({
    required int playerCount,
    required int startingLife,
    required bool commanderDamage,
    required String Function(int index) defaultName,
  }) =>
      GameState(
        players: [
          for (var i = 0; i < playerCount; i++)
            PlayerState(id: i, name: defaultName(i), colorIndex: i, life: startingLife),
        ],
        startingLife: startingLife,
        commanderDamageEnabled: commanderDamage,
        startedAt: DateTime.now(),
      );

  final List<PlayerState> players;
  final int startingLife;
  final bool commanderDamageEnabled;
  final int? monarchId;
  final int? initiativeId;
  final DayNight? dayNight;
  final DateTime? startedAt;

  PlayerState player(int id) => players.firstWhere((p) => p.id == id);

  GameState _replace(PlayerState updated) => _copy(players: [for (final p in players) p.id == updated.id ? updated : p]);

  GameState _copy({
    List<PlayerState>? players,
    int? Function()? monarchId,
    int? Function()? initiativeId,
    DayNight? Function()? dayNight,
  }) =>
      GameState(
        players: players ?? this.players,
        startingLife: startingLife,
        commanderDamageEnabled: commanderDamageEnabled,
        monarchId: monarchId != null ? monarchId() : this.monarchId,
        initiativeId: initiativeId != null ? initiativeId() : this.initiativeId,
        dayNight: dayNight != null ? dayNight() : this.dayNight,
        startedAt: startedAt,
      );

  GameState changeLife(int playerId, int delta) {
    final p = player(playerId);
    return _replace(p.copyWith(life: p.life + delta));
  }

  GameState setCounter(int playerId, String counterId, int value) {
    final p = player(playerId);
    final counters = {...p.counters, counterId: value < 0 ? 0 : value}..removeWhere((_, v) => v == 0);
    return _replace(p.copyWith(counters: counters));
  }

  /// Danni da comandante: aggiornano il contatore per avversario e i punti vita.
  GameState changeCommanderDamage(int targetId, int sourceId, int delta) {
    final p = player(targetId);
    final current = p.commanderDamage[sourceId] ?? 0;
    final next = (current + delta).clamp(0, 999);
    final applied = next - current;
    if (applied == 0) return this;
    final damage = {...p.commanderDamage, sourceId: next}..removeWhere((_, v) => v == 0);
    return _replace(p.copyWith(commanderDamage: damage, life: p.life - applied));
  }

  GameState rename(int playerId, String name) => _replace(player(playerId).copyWith(name: name));

  GameState setColor(int playerId, int colorIndex) => _replace(player(playerId).copyWith(colorIndex: colorIndex));

  GameState setMonarch(int? playerId) => _copy(monarchId: () => playerId);

  GameState setInitiative(int? playerId) => _copy(initiativeId: () => playerId);

  GameState cycleDayNight() => _copy(
        dayNight: () => switch (dayNight) {
          null => DayNight.day,
          DayNight.day => DayNight.night,
          DayNight.night => DayNight.day,
        },
      );

  GameState clearDayNight() => _copy(dayNight: () => null);

  /// Stessa configurazione e stessi giocatori, punti vita e contatori azzerati.
  GameState restart() => GameState(
        players: [for (final p in players) PlayerState(id: p.id, name: p.name, colorIndex: p.colorIndex, life: startingLife)],
        startingLife: startingLife,
        commanderDamageEnabled: commanderDamageEnabled,
        startedAt: DateTime.now(),
      );

  /// Sconfitto per vita ≤ 0, contatore letale (es. 10 veleno) o 21 danni da un comandante.
  bool isDefeated(int playerId) {
    final p = player(playerId);
    if (p.life <= 0) return true;
    for (final def in kPlayerCounters) {
      if (def.lethalAt != null && p.counter(def.id) >= def.lethalAt!) return true;
    }
    return commanderDamageEnabled && p.commanderDamage.values.any((d) => d >= kCommanderDamageLethal);
  }

  Map<String, Object?> toJson() => {
        'players': [for (final p in players) p.toJson()],
        'life': startingLife,
        'cmd': commanderDamageEnabled,
        'monarch': monarchId,
        'initiative': initiativeId,
        'day_night': dayNight?.name,
        'started_at': startedAt?.toIso8601String(),
      };

  factory GameState.fromJson(Map<String, Object?> json) => GameState(
        players: [for (final p in json['players'] as List) PlayerState.fromJson(p as Map<String, Object?>)],
        startingLife: json['life'] as int,
        commanderDamageEnabled: json['cmd'] as bool,
        monarchId: json['monarch'] as int?,
        initiativeId: json['initiative'] as int?,
        dayNight: DayNight.values.where((d) => d.name == json['day_night']).firstOrNull,
        startedAt: DateTime.tryParse(json['started_at'] as String? ?? ''),
      );
}
