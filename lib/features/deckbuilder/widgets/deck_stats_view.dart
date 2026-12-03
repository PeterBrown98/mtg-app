import 'package:material_ui/material_ui.dart';

import '../../../core/database/catalog/catalog_constants.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../data/deck_analysis.dart';

/// Statistiche del mazzo: curva di mana, simboli colorati vs fonti nelle terre, valore di mana medio.
class DeckStatsView extends StatelessWidget {
  const DeckStatsView({super.key, required this.analysis});
  final DeckAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final accent = theme.colorScheme.primary;
    final maxCurve = analysis.curve.fold(1, (m, v) => v > m ? v : m);
    final totalPips = analysis.pips.values.fold(0, (s, v) => s + v);
    final totalSources = analysis.landSources.values.fold(0, (s, v) => s + v);

    Widget title(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 12),
          child: Text(
            text.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(color: muted, letterSpacing: 1.1, fontWeight: FontWeight.w600),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title(l10n.manaCurve),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < analysis.curve.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('${analysis.curve[i]}', style: TextStyle(color: muted, fontSize: 12).tabular),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            height: 100 * analysis.curve[i] / maxCurve,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            i == analysis.curve.length - 1 ? '$i+' : '$i',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.averageManaValue(analysis.averageCmc.toStringAsFixed(2)),
            style: TextStyle(color: muted).tabular,
          ),
          title(l10n.colorBalance),
          Row(children: [
            const SizedBox(width: 34),
            Expanded(child: Text(l10n.colorPips, style: TextStyle(color: muted, fontSize: 12))),
            Expanded(child: Text(l10n.colorSources, style: TextStyle(color: muted, fontSize: 12))),
          ]),
          const SizedBox(height: 8),
          for (final color in MtgColor.values)
            if (analysis.pips[color]! > 0 || analysis.landSources[color]! > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    ManaSymbol(color.symbol, size: 22),
                    const SizedBox(width: 10),
                    Expanded(child: _Bar(value: analysis.pips[color]!, total: totalPips, color: ManaColors.of(color.symbol)!)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Bar(value: analysis.landSources[color]!, total: totalSources, color: ManaColors.of(color.symbol)!),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.total, required this.color});
  final int value;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : value / total;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              color: color,
              backgroundColor: Theme.of(context).colorScheme.outline,
            ),
          ),
        ),
        SizedBox(
          width: 52,
          child: Text(
            '$value · ${(fraction * 100).round()}%',
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11).tabular,
          ),
        ),
      ],
    );
  }
}
