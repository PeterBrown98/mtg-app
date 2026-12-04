import 'package:material_ui/material_ui.dart';

import '../../../core/database/user/user_tables.dart' show Mood;
import '../../../core/l10n/l10n.dart';

export '../../../core/database/user/user_tables.dart' show Mood;

/// Momenti della partita a cui si legano le frasi di un giocatore. Ogni momento ha una
/// categoria ([Mood]) che decide quali immagini mostrare.
/// Il nome dell'enum è la chiave salvata nel database: non rinominare.
enum Moment {
  // Positivi
  damageDealt(Icons.bolt_rounded, Mood.positive, counterpart: true),
  commanderDealt(Icons.gavel_rounded, Mood.positive, counterpart: true),
  lifeGained(Icons.favorite_rounded, Mood.positive),
  eliminates(Icons.sports_kabaddi_rounded, Mood.positive, counterpart: true),
  victory(Icons.military_tech_rounded, Mood.positive),
  monarch(Icons.emoji_events_outlined, Mood.positive),
  // Negativi
  damageTaken(Icons.flash_on_rounded, Mood.negative, counterpart: true),
  commanderTaken(Icons.shield_outlined, Mood.negative, counterpart: true),
  nearDeath(Icons.monitor_heart_outlined, Mood.negative),
  eliminated(Icons.heart_broken_rounded, Mood.negative, counterpart: true),
  // Neutri
  gameStart(Icons.flag_rounded, Mood.neutral),
  turnStart(Icons.play_circle_outline_rounded, Mood.neutral),

  /// Jolly delle frasi: usato quando per un momento non c'è niente di specifico.
  any(Icons.all_inclusive_rounded, Mood.neutral);

  const Moment(this.icon, this.mood, {this.counterpart = false});
  final IconData icon;
  final Mood mood;

  /// Coinvolge un altro giocatore (chi subisce o chi colpisce): le frasi possono
  /// avere un bersaglio.
  final bool counterpart;

  /// Momenti per cui una reazione parte sempre, se l'opzione è attiva.
  bool get isSpecial => this == eliminated || this == eliminates || this == victory;

  /// Precedenza quando a un giocatore succedono più cose insieme (più alto = vince).
  int get priority => switch (this) {
        victory => 12,
        eliminates => 11,
        eliminated => 10,
        commanderDealt => 9,
        commanderTaken => 8,
        nearDeath => 7,
        damageDealt => 6,
        damageTaken => 5,
        lifeGained => 4,
        monarch => 3,
        turnStart => 2,
        gameStart => 1,
        any => 0,
      };

  /// Chiave salvata → momento. `bigHit` (≤ v4) è diventato [damageTaken].
  static Moment? parse(String key) =>
      key == 'bigHit' ? damageTaken : values.where((m) => m.name == key).firstOrNull;

  String label(AppLocalizations l10n) => switch (this) {
        damageDealt => l10n.momentDamageDealt,
        commanderDealt => l10n.momentCommanderDealt,
        lifeGained => l10n.momentLifeGained,
        eliminates => l10n.momentEliminates,
        victory => l10n.momentVictory,
        monarch => l10n.momentMonarch,
        damageTaken => l10n.momentDamageTaken,
        commanderTaken => l10n.momentCommanderTaken,
        nearDeath => l10n.momentNearDeath,
        eliminated => l10n.momentEliminated,
        gameStart => l10n.momentGameStart,
        turnStart => l10n.momentTurnStart,
        any => l10n.momentAny,
      };

  /// "Contro chi" / "Da chi", per i momenti con un altro giocatore.
  String counterpartLabel(AppLocalizations l10n) => mood == Mood.positive ? l10n.phraseTargetAgainst : l10n.phraseTargetFrom;

  static List<Moment> ofMood(Mood mood) => [for (final m in values) if (m.mood == mood && m != any) m];
}

extension MoodUi on Mood {
  String label(AppLocalizations l10n) => switch (this) {
        Mood.positive => l10n.moodPositive,
        Mood.negative => l10n.moodNegative,
        Mood.neutral => l10n.moodNeutral,
      };

  String emoji() => switch (this) {
        Mood.positive => '😄',
        Mood.negative => '😱',
        Mood.neutral => '😐',
      };

  Color get color => switch (this) {
        Mood.positive => const Color(0xFF4CC38A),
        Mood.negative => const Color(0xFFE5606D),
        Mood.neutral => const Color(0xFF9AA3B5),
      };
}
