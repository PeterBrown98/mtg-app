import 'dart:math';

import '../../../core/database/user/user_database.dart';
import '../../players/data/moments.dart';
import '../model/game_state.dart';

/// Qualcosa che è successo in partita: uno o più giocatori (posti) coinvolti, ognuno con
/// il proprio momento. Es. danni da comandante: (attaccante, commanderDealt) e
/// (difensore, commanderTaken). La reazione sceglie **uno solo** di loro.
class Occurrence {
  const Occurrence(this.actors);
  final List<(int seat, Moment moment)> actors;

  bool get isSpecial => actors.any((a) => a.$2.isSpecial);

  @override
  String toString() => 'Occurrence(${actors.map((a) => '${a.$1}:${a.$2.name}').join(', ')})';
}

/// Riconosce i momenti confrontando due stati della partita.
class GameEventDetector {
  final _nearDeathFired = <int>{};

  /// Momenti immediati (un'azione precisa): danni da comandante, monarca/iniziativa, turno.
  List<Occurrence> immediate(GameState before, GameState after) {
    final result = <Occurrence>[];
    for (final target in after.players) {
      final old = before.player(target.id).commanderDamage;
      for (final MapEntry(key: source, value: damage) in target.commanderDamage.entries) {
        if (damage > (old[source] ?? 0)) {
          result.add(Occurrence([(source, Moment.commanderDealt), (target.id, Moment.commanderTaken)]));
        }
      }
    }
    if (after.monarchId != null && after.monarchId != before.monarchId) {
      result.add(Occurrence([(after.monarchId!, Moment.monarch)]));
    }
    if (after.initiativeId != null && after.initiativeId != before.initiativeId) {
      result.add(Occurrence([(after.initiativeId!, Moment.monarch)]));
    }
    if (after.activePlayerId != null && after.activePlayerId != before.activePlayerId) {
      result.add(Occurrence([(after.activePlayerId!, Moment.turnStart)]));
    }
    return result;
  }

  /// Momenti valutati a "colpo concluso" (dopo che i tocchi sui punti vita si sono fermati):
  /// colpo grosso, vicino alla morte, eliminazione, vittoria.
  List<Occurrence> settled(GameState start, GameState now, {required int nearDeathThreshold, int bigHit = 10}) {
    final result = <Occurrence>[];
    final aliveBefore = start.players.where((p) => !start.isDefeated(p.id)).length;
    final alive = now.players.where((p) => !now.isDefeated(p.id)).toList();
    if (aliveBefore > 1 && alive.length == 1) {
      result.add(Occurrence([(alive.single.id, Moment.victory)]));
    }
    for (final p in now.players) {
      final before = start.player(p.id);
      if (!start.isDefeated(p.id) && now.isDefeated(p.id)) {
        final killer = now.lethalCommanderFrom(p.id) ??
            (now.turnTracking && now.activePlayerId != p.id ? now.activePlayerId : null);
        result.add(Occurrence([(p.id, Moment.eliminated), if (killer != null) (killer, Moment.eliminates)]));
        continue;
      }
      if (now.isDefeated(p.id)) continue;
      if (p.life - before.life <= -bigHit) result.add(Occurrence([(p.id, Moment.bigHit)]));
      if (p.life <= nearDeathThreshold && before.life > nearDeathThreshold && _nearDeathFired.add(p.id)) {
        result.add(Occurrence([(p.id, Moment.nearDeath)]));
      }
    }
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

  List<PlayerMedia> _for(List<PlayerMedia> items, Moment moment) {
    final exact = items.where((m) => m.moments.contains(moment.name)).toList();
    return exact.isNotEmpty ? exact : items.where((m) => m.moments.contains(Moment.any.name)).toList();
  }

  List<PlayerMedia> phrasesFor(Moment moment) => _for(phrases, moment);
  List<PlayerMedia> imagesFor(Moment moment) => _for(images, moment);
  bool has(Moment moment) => phrasesFor(moment).isNotEmpty || imagesFor(moment).isNotEmpty;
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

  /// 0 = automatico (10 con 40 punti vita iniziali o più, altrimenti 5).
  final int nearDeathThreshold;

  int thresholdFor(int startingLife) =>
      nearDeathThreshold > 0 ? nearDeathThreshold : (startingLife >= 40 ? 10 : 5);

  ReactionSettings copyWith({
    ReactionFrequency? frequency,
    bool? specialAlways,
    int? cooldownSeconds,
    int? nearDeathThreshold,
  }) =>
      ReactionSettings(
        frequency: frequency ?? this.frequency,
        specialAlways: specialAlways ?? this.specialAlways,
        cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
        nearDeathThreshold: nearDeathThreshold ?? this.nearDeathThreshold,
      );
}

/// Reazione da mostrare: chi, in che momento, quale frase e quale immagine.
class Reaction {
  const Reaction({required this.seat, required this.moment, required this.profile, this.phrase, this.imageFile});
  final int seat;
  final Moment moment;
  final Player profile;
  final PlayerMedia? phrase;

  /// Immagine abbinata alla frase o pescata tra quelle del momento; null = foto profilo.
  final String? imageFile;
}

/// Decide se e cosa far partire. Una sola reazione per volta, mai due audio insieme.
class ReactionPicker {
  ReactionPicker(this._random);

  final Random _random;
  int? _lastPhraseId;
  DateTime? _lastAt;

  Reaction? pick(
    List<Occurrence> occurrences,
    Map<int, SeatContent> seats,
    ReactionSettings settings, {
    required DateTime now,
    bool busy = false,
  }) {
    if (occurrences.isEmpty || busy || settings.frequency == ReactionFrequency.off) return null;
    // I momenti speciali hanno la precedenza; tra gli altri vale il primo.
    final ordered = [...occurrences.where((o) => o.isSpecial), ...occurrences.where((o) => !o.isSpecial)];
    for (final occurrence in ordered) {
      final candidates = [
        for (final (seat, moment) in occurrence.actors)
          if (seats[seat]?.has(moment) ?? false) (seat, moment),
      ];
      if (candidates.isEmpty) continue;
      final forced = settings.specialAlways && occurrence.isSpecial;
      if (!forced) {
        final last = _lastAt;
        if (last != null && now.difference(last).inSeconds < settings.cooldownSeconds) return null;
        if (_random.nextDouble() >= settings.frequency.probability) return null;
      }
      final (seat, moment) = candidates[_random.nextInt(candidates.length)];
      final content = seats[seat]!;
      final phrase = _pickAvoidingLast(content.phrasesFor(moment));
      final linked = phrase?.imageId == null ? null : content.images.where((i) => i.id == phrase!.imageId).firstOrNull;
      final images = content.imagesFor(moment);
      final image = linked ?? (images.isEmpty ? null : images[_random.nextInt(images.length)]);
      _lastAt = now;
      if (phrase != null) _lastPhraseId = phrase.id;
      return Reaction(seat: seat, moment: moment, profile: content.profile, phrase: phrase, imageFile: image?.file);
    }
    return null;
  }

  PlayerMedia? _pickAvoidingLast(List<PlayerMedia> pool) {
    if (pool.isEmpty) return null;
    final options = pool.length > 1 ? pool.where((p) => p.id != _lastPhraseId).toList() : pool;
    return options[_random.nextInt(options.length)];
  }
}
