import 'dart:math';

import '../../../core/database/user/user_database.dart';
import '../../players/data/moments.dart';
import '../model/game_state.dart';

/// Un giocatore (posto) coinvolto in qualcosa che è successo: il suo momento e l'eventuale
/// altro giocatore (chi ha subito, o chi ha colpito). Es. G1 fa danni a G2:
/// `Actor(G1, damageDealt, other: G2)` e `Actor(G2, damageTaken, other: G1)`.
class Actor {
  const Actor(this.seat, this.moment, {this.other});
  final int seat;
  final Moment moment;
  final int? other;

  @override
  bool operator ==(Object other) =>
      other is Actor && other.seat == seat && other.moment == moment && other.other == this.other;

  @override
  int get hashCode => Object.hash(seat, moment, other);

  @override
  String toString() => '$seat:${moment.name}${other == null ? '' : '→$other'}';
}

/// Riconosce i momenti confrontando due stati della partita.
class GameEventDetector {
  final _nearDeathFired = <int>{};

  /// Momenti immediati (un'azione precisa): monarca/iniziativa, inizio turno.
  List<Actor> immediate(GameState before, GameState after) => [
    if (after.monarchId != null && after.monarchId != before.monarchId) Actor(after.monarchId!, Moment.monarch),
    if (after.initiativeId != null && after.initiativeId != before.initiativeId)
      Actor(after.initiativeId!, Moment.monarch),
    if (after.activePlayerId != null && after.activePlayerId != before.activePlayerId)
      Actor(after.activePlayerId!, Moment.turnStart),
  ];

  /// Momenti valutati a "colpo concluso", confrontando lo stato prima della prima variazione
  /// con quello dopo l'ultima: danni (normali e da comandante), vita recuperata, vicino alla
  /// morte, eliminazioni, vittoria.
  ///
  /// Chi fa i danni normali: con il segna-turno, il giocatore di turno (se non è lui stesso
  /// a perdere vita); altrimenti non si sa.
  List<Actor> settled(GameState start, GameState now, {required int nearDeathThreshold}) {
    final result = <Actor>[];
    final active = now.turnTracking ? (start.activePlayerId ?? now.activePlayerId) : null;

    for (final p in now.players) {
      if (start.isDefeated(p.id)) continue;
      final before = start.player(p.id);

      // Danni da comandante (già sottratti anche dai punti vita).
      var commander = 0;
      final commanderSources = <int>[];
      for (final MapEntry(key: source, value: damage) in p.commanderDamage.entries) {
        final delta = damage - (before.commanderDamage[source] ?? 0);
        if (delta <= 0) continue;
        commander += delta;
        commanderSources.add(source);
        result
          ..add(Actor(source, Moment.commanderDealt, other: p.id))
          ..add(Actor(p.id, Moment.commanderTaken, other: source));
      }

      // Il resto della variazione di vita.
      final rest = p.life - before.life + commander;
      final source = active != null && active != p.id ? active : null;
      if (rest < 0) {
        if (source != null) result.add(Actor(source, Moment.damageDealt, other: p.id));
        result.add(Actor(p.id, Moment.damageTaken, other: source));
      } else if (rest > 0) {
        result.add(Actor(p.id, Moment.lifeGained));
      }

      if (now.isDefeated(p.id)) {
        final killer = now.lethalCommanderFrom(p.id) ?? commanderSources.firstOrNull ?? source;
        result.add(Actor(p.id, Moment.eliminated, other: killer));
        if (killer != null) result.add(Actor(killer, Moment.eliminates, other: p.id));
      } else if (p.life <= nearDeathThreshold && before.life > nearDeathThreshold && _nearDeathFired.add(p.id)) {
        result.add(Actor(p.id, Moment.nearDeath));
      }
    }

    final aliveBefore = start.players.where((p) => !start.isDefeated(p.id)).length;
    final alive = now.players.where((p) => !now.isDefeated(p.id)).toList();
    if (aliveBefore > 1 && alive.length == 1) result.add(Actor(alive.single.id, Moment.victory));
    return result;
  }

  void reset() => _nearDeathFired.clear();
}

/// Contenuti di un giocatore seduto al tavolo.
class SeatContent {
  SeatContent({required this.profile, required List<PlayerMedia> media})
    : phrases = media.where((m) => m.kind == PlayerMediaKind.phrase).toList(),
      images = media.where((m) => m.kind == PlayerMediaKind.image).toList();

  final Player profile;
  final List<PlayerMedia> phrases;
  final List<PlayerMedia> images;

  /// Frasi generiche (senza bersaglio) del momento; se non ce ne sono, quelle "Qualsiasi".
  List<PlayerMedia> phrasesFor(Moment moment) {
    final generic = phrases.where((p) => p.targetPlayerId == null).toList();
    final exact = generic.where((p) => p.moments.contains(moment.name)).toList();
    return exact.isNotEmpty ? exact : generic.where((p) => p.moments.contains(Moment.any.name)).toList();
  }

  /// Frasi con bersaglio del momento rivolte a uno dei giocatori (profili) indicati.
  List<PlayerMedia> targetedPhrasesFor(Moment moment, Set<int> profileIds) => [
    if (moment.counterpart)
      for (final p in phrases)
        if (p.targetPlayerId != null &&
            profileIds.contains(p.targetPlayerId) &&
            (p.moments.contains(moment.name) || p.moments.contains(Moment.any.name)))
          p,
  ];

  List<PlayerMedia> imagesOf(Mood mood) => images.where((i) => i.mood == mood).toList();
}

enum ReactionFrequency {
  off(0),
  rare(0.2),
  normal(1 / 3),
  often(0.5),
  always(1);

  const ReactionFrequency(this.probability);
  final double probability;
}

class ReactionSettings {
  const ReactionSettings({
    this.frequency = ReactionFrequency.normal,
    this.specialAlways = true,
    this.cooldownSeconds = 20,
    this.nearDeathThreshold = 0,
  });

  final ReactionFrequency frequency;

  /// Eliminazioni e vittoria: la reazione parte sempre (se c'è qualcosa da mostrare).
  final bool specialAlways;
  final int cooldownSeconds;

  /// 0 = automatico (15 con 40 punti vita iniziali o più, altrimenti 5).
  final int nearDeathThreshold;

  int thresholdFor(int startingLife) => nearDeathThreshold > 0 ? nearDeathThreshold : (startingLife >= 40 ? 15 : 5);

  /// Le frasi con bersaglio sono più frequenti: come tirare il dado due volte.
  double get targetedProbability => 1 - pow(1 - frequency.probability, 2).toDouble();

  ReactionSettings copyWith({
    ReactionFrequency? frequency,
    bool? specialAlways,
    int? cooldownSeconds,
    int? nearDeathThreshold,
  }) => ReactionSettings(
    frequency: frequency ?? this.frequency,
    specialAlways: specialAlways ?? this.specialAlways,
    cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
    nearDeathThreshold: nearDeathThreshold ?? this.nearDeathThreshold,
  );
}

/// Faccia di un giocatore in una reazione: il suo momento e l'immagine (null = foto profilo).
class Face {
  const Face({required this.seat, required this.moment, required this.profile, this.imageFile});
  final int seat;
  final Moment moment;
  final Player profile;
  final String? imageFile;
}

/// Reazione da mostrare: una o più facce (una per giocatore coinvolto) ma **una sola**
/// frase, detta da [speaker].
class Reaction {
  const Reaction({required this.faces, this.speaker, this.phrase});
  final Map<int, Face> faces;
  final int? speaker;
  final PlayerMedia? phrase;

  Face? get speakerFace => speaker == null ? null : faces[speaker];
}

/// Decide se e cosa far partire. Una reazione alla volta, mai due audio insieme.
///
/// Per ogni giocatore coinvolto si tira il dado (le frasi con bersaglio sono più frequenti,
/// i momenti speciali possono partire sempre): chi supera il tiro mostra la sua faccia
/// (immagine della categoria del momento). Tra questi, uno solo parla: si preferisce chi
/// ha una frase con bersaglio.
class ReactionPicker {
  ReactionPicker(this._random);

  final Random _random;
  int? _lastPhraseId;
  DateTime? _lastAt;

  Reaction? pick(
    List<Actor> actors,
    Map<int, SeatContent> seats,
    ReactionSettings settings, {
    required DateTime now,
    bool busy = false,
  }) {
    if (actors.isEmpty || busy || settings.frequency == ReactionFrequency.off) return null;

    // Un momento per giocatore: quello con la precedenza più alta.
    final bySeat = <int, List<Actor>>{};
    for (final a in actors) {
      if (seats.containsKey(a.seat)) (bySeat[a.seat] ??= []).add(a);
    }
    final candidates = <_Candidate>[];
    for (final MapEntry(key: seat, value: list) in bySeat.entries) {
      final moment = list.map((a) => a.moment).reduce((a, b) => a.priority >= b.priority ? a : b);
      final content = seats[seat]!;
      final others = {
        for (final a in list)
          if (a.moment == moment && a.other != null) ?seats[a.other]?.profile.id,
      };
      final c = _Candidate(
        seat: seat,
        moment: moment,
        content: content,
        targeted: content.targetedPhrasesFor(moment, others),
        generic: content.phrasesFor(moment),
        images: content.imagesOf(moment.mood),
      );
      if (c.hasContent) candidates.add(c);
    }
    if (candidates.isEmpty) return null;

    final special = settings.specialAlways && candidates.any((c) => c.moment.isSpecial);
    final last = _lastAt;
    if (!special && last != null && now.difference(last).inSeconds < settings.cooldownSeconds) return null;

    // Ordine stabile (per posto), poi un tiro di dado per giocatore.
    candidates.sort((a, b) => a.seat.compareTo(b.seat));
    final shown = [
      for (final c in candidates)
        if ((settings.specialAlways && c.moment.isSpecial) ||
            _random.nextDouble() <
                (c.targeted.isNotEmpty ? settings.targetedProbability : settings.frequency.probability))
          c,
    ];
    if (shown.isEmpty) return null;

    // Chi parla: prima chi ha frasi con bersaglio, poi i momenti speciali, poi chiunque abbia frasi.
    final speakers = [
      for (final pool in [
        shown.where((c) => c.targeted.isNotEmpty),
        shown.where((c) => c.moment.isSpecial && c.generic.isNotEmpty),
        shown.where((c) => c.generic.isNotEmpty),
      ])
        if (pool.isNotEmpty) pool.toList(),
    ].firstOrNull;
    final speaker = speakers == null ? null : speakers[_random.nextInt(speakers.length)];
    final phrase = speaker == null
        ? null
        : _pickAvoidingLast(speaker.targeted.isNotEmpty ? speaker.targeted : speaker.generic);

    // Una faccia per ognuno: immagine della categoria del momento, altrimenti la foto profilo.
    final faces = {
      for (final c in shown)
        c.seat: Face(
          seat: c.seat,
          moment: c.moment,
          profile: c.content.profile,
          imageFile: c.images.isEmpty ? null : c.images[_random.nextInt(c.images.length)].file,
        ),
    };
    _lastAt = now;
    if (phrase != null) _lastPhraseId = phrase.id;
    return Reaction(faces: faces, speaker: speaker?.seat, phrase: phrase);
  }

  PlayerMedia? _pickAvoidingLast(List<PlayerMedia> pool) {
    if (pool.isEmpty) return null;
    final options = pool.length > 1 ? pool.where((p) => p.id != _lastPhraseId).toList() : pool;
    return options[_random.nextInt(options.length)];
  }
}

class _Candidate {
  _Candidate({
    required this.seat,
    required this.moment,
    required this.content,
    required this.targeted,
    required this.generic,
    required this.images,
  });

  final int seat;
  final Moment moment;
  final SeatContent content;
  final List<PlayerMedia> targeted;
  final List<PlayerMedia> generic;
  final List<PlayerMedia> images;

  bool get hasContent => targeted.isNotEmpty || generic.isNotEmpty || images.isNotEmpty;
}
