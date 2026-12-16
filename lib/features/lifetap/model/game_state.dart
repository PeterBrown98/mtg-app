import 'package:flutter/foundation.dart';

import 'counters.dart';

const int kCommanderDamageLethal = 21;

enum DayNight { day, night }

/// Aspetto del giocatore preso dal suo profilo (copiato nella partita, così la partita
/// salvata non dipende dal database).
@immutable
class SeatLook {
  const SeatLook({
    this.profileId,
    this.photoFile,
    this.playerDeckId,
    this.deckName,
    this.artUuid,
    this.partnerArtUuid,
    this.artFile,
  });

  /// Giocatore della sezione Giocatori (null = ospite).
  final int? profileId;
  final String? photoFile;

  /// Mazzo del giocatore scelto per la partita e la sua immagine.
  final int? playerDeckId;
  final String? deckName;
  final String? artUuid;
  final String? partnerArtUuid;
  final String? artFile;

  bool get hasArt => artUuid != null || artFile != null;

  static const empty = SeatLook();

  Map<String, Object?> toJson() => {
        if (profileId != null) 'profile': profileId,
        if (photoFile != null) 'photo': photoFile,
        if (playerDeckId != null) 'deck': playerDeckId,
        if (deckName != null) 'deck_name': deckName,
        if (artUuid != null) 'art': artUuid,
        if (partnerArtUuid != null) 'art2': partnerArtUuid,
        if (artFile != null) 'art_file': artFile,
      };

  factory SeatLook.fromJson(Map<String, Object?> json) => SeatLook(
        profileId: json['profile'] as int?,
        photoFile: json['photo'] as String?,
        playerDeckId: json['deck'] as int?,
        deckName: json['deck_name'] as String?,
        artUuid: json['art'] as String?,
        partnerArtUuid: json['art2'] as String?,
        artFile: json['art_file'] as String?,
      );

  /// Stesso giocatore con un altro mazzo/immagine (cambio di mazzo durante la partita).
  SeatLook withDeck({int? playerDeckId, String? deckName, String? artUuid, String? partnerArtUuid, String? artFile}) =>
      SeatLook(
        profileId: profileId,
        photoFile: photoFile,
        playerDeckId: playerDeckId,
        deckName: deckName,
        artUuid: artUuid,
        partnerArtUuid: partnerArtUuid,
        artFile: artFile,
      );
}

@immutable
class PlayerState {
  const PlayerState({
    required this.id,
    required this.name,
    required this.colorIndex,
    required this.life,
    this.counters = const {},
    this.commanderDamage = const {},
    this.look = SeatLook.empty,
  });

  final int id;
  final String name;
  final int colorIndex;
  final int life;

  /// Contatori secondari per id di [PlayerCounterDefinition].
  final Map<String, int> counters;

  /// Danni da comandante ricevuti, per id del giocatore che li ha inflitti.
  final Map<int, int> commanderDamage;

  final SeatLook look;

  int counter(String id) => counters[id] ?? 0;

  PlayerState copyWith({
    String? name,
    int? colorIndex,
    int? life,
    Map<String, int>? counters,
    Map<int, int>? commanderDamage,
    SeatLook? look,
  }) =>
      PlayerState(
        id: id,
        name: name ?? this.name,
        colorIndex: colorIndex ?? this.colorIndex,
        life: life ?? this.life,
        counters: counters ?? this.counters,
        commanderDamage: commanderDamage ?? this.commanderDamage,
        look: look ?? this.look,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'color': colorIndex,
        'life': life,
        'counters': counters,
        'cmd': {for (final e in commanderDamage.entries) '${e.key}': e.value},
        'look': look.toJson(),
      };

  factory PlayerState.fromJson(Map<String, Object?> json) => PlayerState(
        id: json['id'] as int,
        name: json['name'] as String,
        colorIndex: json['color'] as int,
        life: json['life'] as int,
        counters: (json['counters'] as Map? ?? const {}).map((k, v) => MapEntry(k as String, v as int)),
        commanderDamage:
            (json['cmd'] as Map? ?? const {}).map((k, v) => MapEntry(int.parse(k as String), v as int)),
        look: SeatLook.fromJson((json['look'] as Map?)?.cast<String, Object?>() ?? const {}),
      );
}

/// Chi siede a un posto all'avvio della partita.
typedef SeatSetup = ({String name, int colorIndex, SeatLook look});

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
    this.turnTracking = false,
    this.activePlayerId,
    this.turn = 0,
    this.firstPlayerId,
  });

  factory GameState.newGame({
    required int playerCount,
    required int startingLife,
    required bool commanderDamage,
    required String Function(int index) defaultName,
    List<SeatSetup?> seats = const [],
    bool turnTracking = false,
  }) =>
      GameState(
        players: [
          for (var i = 0; i < playerCount; i++)
            PlayerState(
              id: i,
              name: seats.elementAtOrNull(i)?.name ?? defaultName(i),
              colorIndex: seats.elementAtOrNull(i)?.colorIndex ?? i,
              life: startingLife,
              look: seats.elementAtOrNull(i)?.look ?? SeatLook.empty,
            ),
        ],
        startingLife: startingLife,
        commanderDamageEnabled: commanderDamage,
        startedAt: DateTime.now(),
        turnTracking: turnTracking,
      );

  final List<PlayerState> players;
  final int startingLife;
  final bool commanderDamageEnabled;
  final int? monarchId;
  final int? initiativeId;
  final DayNight? dayNight;
  final DateTime? startedAt;

  /// Segna-turno: giocatore di turno (null = non ancora scelto) e numero del turno.
  final bool turnTracking;
  final int? activePlayerId;
  final int turn;

  /// Chi ha iniziato la partita: il turno aumenta ogni volta che il giro torna a lui.
  final int? firstPlayerId;

  PlayerState player(int id) => players.firstWhere((p) => p.id == id);

  GameState _replace(PlayerState updated) => _copy(players: [for (final p in players) p.id == updated.id ? updated : p]);

  GameState _copy({
    List<PlayerState>? players,
    int? Function()? monarchId,
    int? Function()? initiativeId,
    DayNight? Function()? dayNight,
    int? Function()? activePlayerId,
    int? turn,
    int? Function()? firstPlayerId,
  }) =>
      GameState(
        players: players ?? this.players,
        startingLife: startingLife,
        commanderDamageEnabled: commanderDamageEnabled,
        monarchId: monarchId != null ? monarchId() : this.monarchId,
        initiativeId: initiativeId != null ? initiativeId() : this.initiativeId,
        dayNight: dayNight != null ? dayNight() : this.dayNight,
        startedAt: startedAt,
        turnTracking: turnTracking,
        activePlayerId: activePlayerId != null ? activePlayerId() : this.activePlayerId,
        turn: turn ?? this.turn,
        firstPlayerId: firstPlayerId != null ? firstPlayerId() : this.firstPlayerId,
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

  GameState setLook(int playerId, SeatLook look) => _replace(player(playerId).copyWith(look: look));

  /// Scambia di posto due giocatori al tavolo (tutto il resto li segue: vita, contatori,
  /// danni). L'ordine dei turni segue i posti, in senso orario.
  GameState swapSeats(int a, int b) {
    final i = players.indexWhere((p) => p.id == a);
    final j = players.indexWhere((p) => p.id == b);
    if (i < 0 || j < 0 || i == j) return this;
    final list = [...players];
    list[i] = players[j];
    list[j] = players[i];
    return _copy(players: list);
  }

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

  /// Il giocatore indicato inizia (o riprende) il turno. All'inizio della partita (o finché
  /// nel primo giro nessuno ha ancora passato) diventa anche il primo giocatore.
  GameState setActivePlayer(int playerId) {
    final opening = turn == 0 || (turn == 1 && activePlayerId == firstPlayerId);
    return _copy(
      activePlayerId: () => playerId,
      turn: turn == 0 ? 1 : turn,
      firstPlayerId: opening ? () => playerId : null,
    );
  }

  /// Passa al prossimo giocatore in senso orario ancora in gioco. Il turno aumenta di 1
  /// ogni volta che si completa un giro, cioè quando si torna (o si supera, se è stato
  /// eliminato) il giocatore che ha iniziato.
  GameState passTurn() {
    final current = activePlayerId;
    if (current == null) return setActivePlayer(players.first.id);
    final alive = players.where((p) => p.id == current || !isDefeated(p.id)).toList();
    final index = alive.indexWhere((p) => p.id == current);
    final next = alive[(index + 1) % alive.length];
    final n = players.length;
    final firstIndex = players.indexWhere((p) => p.id == (firstPlayerId ?? players.first.id)).clamp(0, n - 1);
    int pos(int id) => (players.indexWhere((p) => p.id == id) - firstIndex) % n;
    return _copy(activePlayerId: () => next.id, turn: pos(next.id) <= pos(current) ? turn + 1 : turn);
  }

  /// Stessa configurazione e stessi giocatori, punti vita e contatori azzerati.
  GameState restart() => GameState(
        players: [
          for (final p in players)
            PlayerState(id: p.id, name: p.name, colorIndex: p.colorIndex, life: startingLife, look: p.look),
        ],
        startingLife: startingLife,
        commanderDamageEnabled: commanderDamageEnabled,
        startedAt: DateTime.now(),
        turnTracking: turnTracking,
      );

  /// Sconfitto per vita ≤ 0, contatore letale (es. 10 veleno) o 21 danni da un comandante.
  bool isDefeated(int playerId) {
    final p = player(playerId);
    if (p.life <= 0) return true;
    for (final def in kPlayerCounters) {
      if (def.lethalAt != null && p.counter(def.id) >= def.lethalAt!) return true;
    }
    return lethalCommanderFrom(playerId) != null;
  }

  /// Giocatore il cui comandante ha inflitto 21 danni a [playerId], se c'è.
  int? lethalCommanderFrom(int playerId) {
    if (!commanderDamageEnabled) return null;
    return player(playerId).commanderDamage.entries.where((e) => e.value >= kCommanderDamageLethal).firstOrNull?.key;
  }

  Map<String, Object?> toJson() => {
        'players': [for (final p in players) p.toJson()],
        'life': startingLife,
        'cmd': commanderDamageEnabled,
        'monarch': monarchId,
        'initiative': initiativeId,
        'day_night': dayNight?.name,
        'started_at': startedAt?.toIso8601String(),
        'turns': turnTracking,
        'active': activePlayerId,
        'turn': turn,
        'first': firstPlayerId,
      };

  factory GameState.fromJson(Map<String, Object?> json) => GameState(
        players: [for (final p in json['players'] as List) PlayerState.fromJson(p as Map<String, Object?>)],
        startingLife: json['life'] as int,
        commanderDamageEnabled: json['cmd'] as bool,
        monarchId: json['monarch'] as int?,
        initiativeId: json['initiative'] as int?,
        dayNight: DayNight.values.where((d) => d.name == json['day_night']).firstOrNull,
        startedAt: DateTime.tryParse(json['started_at'] as String? ?? ''),
        turnTracking: json['turns'] as bool? ?? false,
        activePlayerId: json['active'] as int?,
        turn: json['turn'] as int? ?? 0,
        firstPlayerId: json['first'] as int?,
      );
}
