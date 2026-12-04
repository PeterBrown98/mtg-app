import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';

/// Definizione di un contatore secondario del giocatore.
///
/// Architettura estensibile: per aggiungere una meccanica (Storm, Radiazioni, mana pool…)
/// basta registrare una nuova definizione in [kPlayerCounters]; pannello e scheda del
/// giocatore la mostrano automaticamente tramite il widget generico dei contatori.
class PlayerCounterDefinition {
  const PlayerCounterDefinition({
    required this.id,
    required this.icon,
    required this.color,
    required this.label,
    this.lethalAt,
  });

  /// Chiave stabile (salvata nello stato della partita).
  final String id;
  final IconData icon;
  final Color color;
  final String Function(AppLocalizations l10n) label;

  /// Se il valore raggiunge questa soglia il giocatore ha perso (es. 10 veleno).
  final int? lethalAt;
}

const kPoison = 'poison';
const kCommanderTax = 'commander_tax';

final List<PlayerCounterDefinition> kPlayerCounters = [
  PlayerCounterDefinition(
    id: kPoison,
    icon: Icons.coronavirus_outlined,
    color: const Color(0xFF7ED957),
    label: (l) => l.counterPoison,
    lethalAt: 10,
  ),
  PlayerCounterDefinition(
    id: kCommanderTax,
    icon: Icons.workspace_premium_outlined,
    color: const Color(0xFFF5B83D),
    label: (l) => l.counterCommanderTax,
  ),
  PlayerCounterDefinition(
    id: 'energy',
    icon: Icons.bolt_rounded,
    color: const Color(0xFFFFD84D),
    label: (l) => l.counterEnergy,
  ),
  PlayerCounterDefinition(
    id: 'experience',
    icon: Icons.auto_awesome_outlined,
    color: const Color(0xFFB59CFF),
    label: (l) => l.counterExperience,
  ),
  PlayerCounterDefinition(
    id: 'rad',
    icon: Icons.warning_amber_rounded,
    color: const Color(0xFF9BE15D),
    label: (l) => l.counterRad,
  ),
  PlayerCounterDefinition(
    id: 'storm',
    icon: Icons.storm_outlined,
    color: const Color(0xFF6EC6FF),
    label: (l) => l.counterStorm,
  ),
];

PlayerCounterDefinition? counterById(String id) => kPlayerCounters.where((c) => c.id == id).firstOrNull;
