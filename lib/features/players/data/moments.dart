import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';

/// Momenti della partita a cui si possono associare immagini e frasi di un giocatore.
/// Il nome dell'enum è la chiave salvata nel database: non rinominare.
enum Moment {
  /// Jolly: usato quando per un momento non c'è niente di specifico.
  any(Icons.all_inclusive_rounded),
  gameStart(Icons.flag_rounded),
  turnStart(Icons.play_circle_outline_rounded),
  commanderDealt(Icons.gavel_rounded),
  commanderTaken(Icons.shield_outlined),
  bigHit(Icons.flash_on_rounded),
  nearDeath(Icons.monitor_heart_outlined),
  eliminated(Icons.heart_broken_rounded),
  eliminates(Icons.sports_kabaddi_rounded),
  monarch(Icons.emoji_events_outlined),
  victory(Icons.military_tech_rounded);

  const Moment(this.icon);
  final IconData icon;

  /// Momenti per cui una reazione parte sempre, se l'opzione è attiva.
  bool get isSpecial => this == eliminated || this == eliminates || this == victory;

  static Moment? parse(String key) => values.where((m) => m.name == key).firstOrNull;

  String label(AppLocalizations l10n) => switch (this) {
        any => l10n.momentAny,
        gameStart => l10n.momentGameStart,
        turnStart => l10n.momentTurnStart,
        commanderDealt => l10n.momentCommanderDealt,
        commanderTaken => l10n.momentCommanderTaken,
        bigHit => l10n.momentBigHit,
        nearDeath => l10n.momentNearDeath,
        eliminated => l10n.momentEliminated,
        eliminates => l10n.momentEliminates,
        monarch => l10n.momentMonarch,
        victory => l10n.momentVictory,
      };
}
