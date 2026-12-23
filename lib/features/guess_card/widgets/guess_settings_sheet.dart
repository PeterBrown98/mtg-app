import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/catalog/catalog_constants.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../../cards_search/data/search_query.dart';
import '../../cards_search/search_labels.dart';
import '../data/guess_logic.dart';
import '../guess_providers.dart';

const _poolSteps = <int?>[100, 250, 500, 1000, 2000, 3000, 5000, 10000, null];
const _attemptSteps = <int?>[5, 6, 8, 10, 12, 15, 20, 25, 30, null];
const _hintSteps = [0, 1, 2, 3, 4, 5];
const _firstYear = 1993;

/// Impostazioni del minigioco. Ritorna true se si è scelto "Salva e nuova partita".
Future<bool?> showGuessSettingsSheet(BuildContext context) => showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const FractionallySizedBox(heightFactor: 0.9, child: _GuessSettingsSheet()),
    );

class _GuessSettingsSheet extends ConsumerStatefulWidget {
  const _GuessSettingsSheet();

  @override
  ConsumerState<_GuessSettingsSheet> createState() => _GuessSettingsSheetState();
}

class _GuessSettingsSheetState extends ConsumerState<_GuessSettingsSheet> {
  late GuessSettings _s = ref.read(guessSettingsProvider);

  void _update(GuessSettings s) {
    HapticFeedback.selectionClick();
    setState(() => _s = s);
  }

  Future<void> _save({required bool restart}) async {
    await ref.read(guessSettingsProvider.notifier).set(_s);
    if (mounted) Navigator.pop(context, restart);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final lastYear = DateTime.now().year;
    final pool = ref.watch(guessPoolSizeProvider(_s));

    Widget section(String title, String? value) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 2),
          child: Row(children: [
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
            if (value != null) Text(value, style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600).tabular),
          ]),
        );

    int stepIndex<T>(List<T> steps, T value) {
      final i = steps.indexOf(value);
      return i < 0 ? steps.length ~/ 2 : i;
    }

    final poolIndex = stepIndex(_poolSteps, _s.poolSize);
    final attemptIndex = stepIndex(_attemptSteps, _s.maxAttempts);
    final hintIndex = stepIndex(_hintSteps, _s.hintEvery);
    final from = _s.minYear ?? _firstYear;
    final to = _s.maxYear ?? lastYear;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Row(children: [
            Expanded(child: Text(l10n.guessSettingsTitle, style: Theme.of(context).textTheme.titleLarge)),
            Text(
              pool.value == null ? '' : l10n.guessPoolCount(pool.value!),
              style: TextStyle(
                color: pool.value == 0 ? AppColors.negative : muted,
                fontWeight: FontWeight.w600,
              ).tabular,
            ),
          ]),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            children: [
              section(
                l10n.guessPoolSize,
                _s.poolSize == null ? l10n.guessPoolAll : l10n.guessPoolTop(_s.poolSize!),
              ),
              Slider(
                value: poolIndex.toDouble(),
                max: (_poolSteps.length - 1).toDouble(),
                divisions: _poolSteps.length - 1,
                onChanged: (v) => _update(_s.copyWith(poolSize: () => _poolSteps[v.round()])),
              ),
              section(
                l10n.guessYears,
                _s.minYear == null && _s.maxYear == null ? l10n.guessYearsAny : l10n.guessYearsRange(from, to),
              ),
              RangeSlider(
                values: RangeValues(from.toDouble(), to.toDouble()),
                min: _firstYear.toDouble(),
                max: lastYear.toDouble(),
                divisions: lastYear - _firstYear,
                labels: RangeLabels('$from', '$to'),
                onChanged: (r) => _update(_s.copyWith(
                  minYear: () => r.start.round() <= _firstYear ? null : r.start.round(),
                  maxYear: () => r.end.round() >= lastYear ? null : r.end.round(),
                )),
              ),
              section(l10n.guessFormat, null),
              const SizedBox(height: 6),
              DropdownButtonFormField<String?>(
                initialValue: _s.format,
                isExpanded: true,
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.guessFormatAny)),
                  for (final f in kFormats) DropdownMenuItem(value: f, child: Text(kFormatLabels[f] ?? f)),
                ],
                onChanged: (f) => _update(_s.copyWith(format: () => f)),
              ),
              section(l10n.guessColors, null),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (symbol, bit) in [
                    for (final c in MtgColor.values) (c.symbol, c.bit),
                    ('C', GuessSettings.kColorless),
                  ])
                    FilterChip(
                      showCheckmark: false,
                      avatar: ManaSymbol(symbol, size: 18),
                      label: Text(symbol),
                      selected: (_s.colors & bit) != 0,
                      onSelected: (on) {
                        final next = on ? _s.colors | bit : _s.colors & ~bit;
                        if (next != 0) _update(_s.copyWith(colors: next));
                      },
                    ),
                ],
              ),
              section(l10n.guessTypes, null),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in CardType.values)
                    FilterChip(
                      label: Text(l10n.cardType(t)),
                      selected: (_s.types & t.bit) != 0,
                      onSelected: (on) => _update(_s.copyWith(types: on ? _s.types | t.bit : _s.types & ~t.bit)),
                    ),
                ],
              ),
              section(
                l10n.guessMaxAttempts,
                _s.maxAttempts == null ? l10n.guessUnlimited : '${_s.maxAttempts}',
              ),
              Slider(
                value: attemptIndex.toDouble(),
                max: (_attemptSteps.length - 1).toDouble(),
                divisions: _attemptSteps.length - 1,
                onChanged: (v) => _update(_s.copyWith(maxAttempts: () => _attemptSteps[v.round()])),
              ),
              section(
                l10n.guessHintEvery,
                _s.hintEvery == 0 ? l10n.guessHintEveryOff : l10n.guessHintEveryN(_s.hintEvery),
              ),
              Slider(
                value: hintIndex.toDouble(),
                max: (_hintSteps.length - 1).toDouble(),
                divisions: _hintSteps.length - 1,
                onChanged: (v) => _update(_s.copyWith(hintEvery: _hintSteps[v.round()])),
              ),
              const SizedBox(height: 8),
              Text(l10n.guessSettingsNote, style: TextStyle(color: muted, fontSize: 12)),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(children: [
              Expanded(
                child: OutlinedButton(onPressed: () => _save(restart: false), child: Text(l10n.save)),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: pool.value == 0 ? null : () => _save(restart: true),
                  child: Text(l10n.guessSaveAndNew),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
