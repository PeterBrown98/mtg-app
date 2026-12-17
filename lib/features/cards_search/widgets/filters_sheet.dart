import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/catalog/catalog_constants.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../data/card_search_repository.dart';
import '../data/search_query.dart';
import '../search_labels.dart';
import '../search_providers.dart';

Future<void> showFiltersSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => const FractionallySizedBox(heightFactor: 0.92, child: _FiltersSheet()),
    );

/// Pannello filtri: lavora su una bozza e mostra in tempo reale quante carte risultano.
class _FiltersSheet extends ConsumerStatefulWidget {
  const _FiltersSheet();

  @override
  ConsumerState<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<_FiltersSheet> {
  late SearchQuery _draft;
  late final TextEditingController _subtype;

  /// Condizioni sul testo: un campo per riga (almeno una riga, anche vuota).
  final List<({TextEditingController controller, bool exclude})> _rules = [];
  late final TextEditingController _priceMin;
  late final TextEditingController _priceMax;
  int _lastCount = 0;

  static const _cmcMaxSlider = 10;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(searchQueryControllerProvider);
    _subtype = TextEditingController(text: _draft.subtype);
    for (final r in _draft.textRules.isEmpty ? const [TextRule('')] : _draft.textRules) {
      _rules.add((controller: TextEditingController(text: r.text), exclude: r.exclude));
    }
    _priceMin = TextEditingController(text: _centsToText(_draft.priceMinCents));
    _priceMax = TextEditingController(text: _centsToText(_draft.priceMaxCents));
  }

  @override
  void dispose() {
    for (final c in [_subtype, _priceMin, _priceMax, for (final r in _rules) r.controller]) {
      c.dispose();
    }
    super.dispose();
  }

  static String _centsToText(int? cents) =>
      cents == null ? '' : (cents / 100).toStringAsFixed(cents % 100 == 0 ? 0 : 2);

  static int? _textToCents(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    return value == null ? null : (value * 100).round();
  }

  void _update(SearchQuery draft) {
    HapticFeedback.selectionClick();
    setState(() => _draft = draft);
  }

  void _reset() {
    for (final c in [_subtype, _priceMin, _priceMax]) {
      c.clear();
    }
    for (final r in _rules.skip(1)) {
      r.controller.dispose();
    }
    _rules
      ..removeRange(1, _rules.length)
      ..[0] = (controller: _rules.first.controller..clear(), exclude: false);
    _update(_draft.withoutFilters());
  }

  /// Riporta le righe di testo nella bozza.
  void _syncRules() => setState(() => _draft = _draft.copyWith(textRules: [
        for (final r in _rules)
          if (r.controller.text.trim().isNotEmpty) TextRule(r.controller.text, exclude: r.exclude),
      ]));

  void _addRule() {
    _rules.add((controller: TextEditingController(), exclude: false));
    _syncRules();
  }

  void _removeRule(int i) {
    if (_rules.length == 1) {
      _rules[0].controller.clear();
      _rules[0] = (controller: _rules[0].controller, exclude: false);
    } else {
      _rules.removeAt(i).controller.dispose();
    }
    _syncRules();
  }

  void _toggleExclude(int i) {
    HapticFeedback.selectionClick();
    _rules[i] = (controller: _rules[i].controller, exclude: !_rules[i].exclude);
    _syncRules();
  }

  /// Tipo: spento → richiesto → escluso → spento.
  void _cycleType(CardType type) {
    final bit = type.bit;
    if (_draft.types & bit != 0) {
      _update(_draft.copyWith(types: _draft.types & ~bit, excludedTypes: _draft.excludedTypes | bit));
    } else if (_draft.excludedTypes & bit != 0) {
      _update(_draft.copyWith(excludedTypes: _draft.excludedTypes & ~bit));
    } else {
      _update(_draft.copyWith(types: _draft.types | bit));
    }
  }

  void _apply() {
    ref.read(searchQueryControllerProvider.notifier).applyFilters(_draft);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = ref.watch(searchCountProvider(_draft));
    _lastCount = count.value ?? _lastCount;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.filtersTitle, style: Theme.of(context).textTheme.titleLarge),
              ),
              TextButton(onPressed: _reset, child: Text(l10n.filtersReset)),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _Section(l10n.filterColors),
              _ColorPicker(
                colors: _draft.colors,
                colorless: _draft.colorless,
                onChanged: (colors, colorless) =>
                    _update(_draft.copyWith(colors: colors, colorless: colorless)),
              ),
              const SizedBox(height: 10),
              SegmentedButton<ColorMatch>(
                showSelectedIcon: false,
                segments: [
                  for (final m in ColorMatch.values) ButtonSegment(value: m, label: Text(l10n.colorMatch(m))),
                ],
                selected: {_draft.colorMatch},
                onSelectionChanged: (s) => _update(_draft.copyWith(colorMatch: s.first)),
              ),
              _Section(l10n.filterIdentity, hint: l10n.filterIdentityHint),
              _ColorPicker(
                colors: _draft.identity ?? 0,
                colorless: false,
                showColorless: false,
                onChanged: (colors, _) => _update(_draft.copyWith(identity: () => colors == 0 ? null : colors)),
              ),
              _Section(l10n.filterTypes, hint: l10n.filterTypesHint),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in CardType.values)
                    _TriChip(
                      label: l10n.cardType(type),
                      included: _draft.types & type.bit != 0,
                      excluded: _draft.excludedTypes & type.bit != 0,
                      onTap: () => _cycleType(type),
                    ),
                ],
              ),
              if (_draft.types & (_draft.types - 1) != 0) ...[
                const SizedBox(height: 10),
                _ModeSwitch(
                  mode: _draft.typeMode,
                  allLabel: l10n.typeMatchAll,
                  anyLabel: l10n.typeMatchAny,
                  onChanged: (m) => _update(_draft.copyWith(typeMode: m)),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _subtype,
                decoration: InputDecoration(labelText: l10n.filterSubtype, hintText: l10n.filterSubtypeHint),
                onChanged: (v) => setState(() => _draft = _draft.copyWith(subtype: v)),
              ),
              _Section(l10n.filterOracleText, hint: l10n.filterOracleTextHint),
              for (final (i, r) in _rules.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      _ExcludeToggle(exclude: r.exclude, onTap: () => _toggleExclude(i)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          key: ValueKey('textRule$i'),
                          controller: r.controller,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            hintText: i == 0 ? l10n.textRuleHint : null,
                            isDense: true,
                            suffixIcon: _rules.length > 1 || r.controller.text.isNotEmpty
                                ? IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => _removeRule(i))
                                : null,
                          ),
                          onChanged: (_) => _syncRules(),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_rules.where((r) => !r.exclude && r.controller.text.trim().isNotEmpty).length > 1)
                Align(
                  alignment: Alignment.centerLeft,
                  child: _ModeSwitch(
                    mode: _draft.textMode,
                    allLabel: l10n.textMatchAll,
                    anyLabel: l10n.textMatchAny,
                    onChanged: (m) => _update(_draft.copyWith(textMode: m)),
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addRule,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.addTextRule),
                ),
              ),
              _Section(l10n.filterCmc),
              _CmcRange(
                min: _draft.cmcMin,
                max: _draft.cmcMax,
                sliderMax: _cmcMaxSlider,
                onChanged: (min, max) => _update(_draft.copyWith(cmcMin: () => min, cmcMax: () => max)),
              ),
              _Section(l10n.filterPower),
              _CmcRange(
                min: _draft.powerMin,
                max: _draft.powerMax,
                sliderMax: _cmcMaxSlider,
                onChanged: (min, max) => _update(_draft.copyWith(powerMin: () => min, powerMax: () => max)),
              ),
              _Section(l10n.filterToughness),
              _CmcRange(
                min: _draft.toughnessMin,
                max: _draft.toughnessMax,
                sliderMax: _cmcMaxSlider,
                onChanged: (min, max) => _update(_draft.copyWith(toughnessMin: () => min, toughnessMax: () => max)),
              ),
              _Section(l10n.filterRarity),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final rarity in Rarity.values)
                    FilterChip(
                      label: Text(l10n.rarity(rarity)),
                      selected: _draft.rarities & rarity.bit != 0,
                      onSelected: (_) => _update(_draft.copyWith(rarities: _draft.rarities ^ rarity.bit)),
                    ),
                ],
              ),
              _Section(l10n.filterFormat),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final format in kMainFormats)
                    ChoiceChip(
                      label: Text(kFormatLabels[format]!),
                      selected: _draft.format == format,
                      onSelected: (selected) =>
                          _update(_draft.copyWith(format: () => selected ? format : null)),
                    ),
                ],
              ),
              _Section(l10n.filterSet),
              _SetPickerField(
                setCode: _draft.setCode,
                onChanged: (code) => _update(_draft.copyWith(setCode: () => code)),
              ),
              _Section(l10n.filterSpecial),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: Text(l10n.gameChanger),
                    selected: _draft.gameChanger,
                    onSelected: (v) => _update(_draft.copyWith(gameChanger: v)),
                  ),
                  FilterChip(
                    label: Text(l10n.reservedList),
                    selected: _draft.reserved,
                    onSelected: (v) => _update(_draft.copyWith(reserved: v)),
                  ),
                ],
              ),
              _Section(l10n.filterPrice),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _priceMin,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l10n.priceMin),
                      onChanged: (v) =>
                          setState(() => _draft = _draft.copyWith(priceMinCents: () => _textToCents(v))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _priceMax,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l10n.priceMax),
                      onChanged: (v) =>
                          setState(() => _draft = _draft.copyWith(priceMaxCents: () => _textToCents(v))),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _apply,
                child: Text(l10n.filtersApply(_lastCount)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, {this.hint});
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(hint!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

/// Chip a tre stati per i tipi: spento, richiesto (spunta), escluso (rosso, barrato).
class _TriChip extends StatelessWidget {
  const _TriChip({required this.label, required this.included, required this.excluded, required this.onTap});
  final String label;
  final bool included;
  final bool excluded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (!excluded) {
      return FilterChip(label: Text(label), selected: included, onSelected: (_) => onTap());
    }
    return FilterChip(
      label: Text(label, style: TextStyle(decoration: TextDecoration.lineThrough, color: scheme.error)),
      avatar: Icon(Icons.block_rounded, size: 18, color: scheme.error),
      selected: true,
      showCheckmark: false,
      selectedColor: scheme.error.withValues(alpha: 0.14),
      side: BorderSide(color: scheme.error.withValues(alpha: 0.6)),
      onSelected: (_) => onTap(),
    );
  }
}

/// "Contiene" / "Non contiene" davanti a una condizione di testo.
class _ExcludeToggle extends StatelessWidget {
  const _ExcludeToggle({required this.exclude, required this.onTap});
  final bool exclude;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final color = exclude ? scheme.error : scheme.primary;
    return Tooltip(
      message: exclude ? l10n.textRuleExcludes : l10n.textRuleContains,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Icon(exclude ? Icons.remove_rounded : Icons.add_rounded, color: color),
        ),
      ),
    );
  }
}

/// Interruttore E / O tra più condizioni.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.allLabel, required this.anyLabel, required this.onChanged});
  final MatchMode mode;
  final String allLabel;
  final String anyLabel;
  final ValueChanged<MatchMode> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<MatchMode>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: [
          ButtonSegment(value: MatchMode.all, label: Text(allLabel)),
          ButtonSegment(value: MatchMode.any, label: Text(anyLabel)),
        ],
        selected: {mode},
        onSelectionChanged: (s) => onChanged(s.first),
      );
}

/// Selettore WUBRG (+ incolore) con simboli di mana grandi e toccabili.
class _ColorPicker extends StatelessWidget {
  const _ColorPicker({
    required this.colors,
    required this.colorless,
    required this.onChanged,
    this.showColorless = true,
  });

  final int colors;
  final bool colorless;
  final bool showColorless;
  final void Function(int colors, bool colorless) onChanged;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;

    Widget toggle(String symbol, bool selected, VoidCallback onTap) => GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: selected ? accent : Colors.transparent, width: 2),
            ),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: selected ? 1 : 0.45,
              child: ManaSymbol(symbol, size: 34),
            ),
          ),
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final color in MtgColor.values)
          toggle(color.symbol, !colorless && colors & color.bit != 0, () => onChanged(colors ^ color.bit, false)),
        if (showColorless) toggle('C', colorless, () => onChanged(0, !colorless)),
      ],
    );
  }
}

class _CmcRange extends StatelessWidget {
  const _CmcRange({required this.min, required this.max, required this.sliderMax, required this.onChanged});

  final int? min;
  final int? max;
  final int sliderMax;
  final void Function(int? min, int? max) onChanged;

  @override
  Widget build(BuildContext context) {
    final values = RangeValues((min ?? 0).toDouble(), (max ?? sliderMax).toDouble());
    String label(double v) => v.round() >= sliderMax ? '$sliderMax+' : '${v.round()}';
    return RangeSlider(
      values: values,
      min: 0,
      max: sliderMax.toDouble(),
      divisions: sliderMax,
      labels: RangeLabels(label(values.start), label(values.end)),
      onChanged: (v) {
        final start = v.start.round();
        final end = v.end.round();
        onChanged(start == 0 ? null : start, end >= sliderMax ? null : end);
      },
    );
  }
}

class _SetPickerField extends ConsumerWidget {
  const _SetPickerField({required this.setCode, required this.onChanged});

  final String? setCode;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sets = ref.watch(catalogSetsProvider).value ?? const <SetInfo>[];
    final selected = sets.where((s) => s.code == setCode).firstOrNull;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final picked = await showModalBottomSheet<_SetChoice>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (_) => FractionallySizedBox(heightFactor: 0.85, child: _SetPickerSheet(sets: sets)),
        );
        if (picked != null) onChanged(picked.code);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          suffixIcon: setCode == null
              ? const Icon(Icons.expand_more_rounded)
              : IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => onChanged(null)),
        ),
        child: Text(
          selected == null ? (setCode?.toUpperCase() ?? l10n.filterAny) : '${selected.name} (${selected.code.toUpperCase()})',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// Risultato del selettore set (code null = qualsiasi).
class _SetChoice {
  const _SetChoice(this.code);
  final String? code;
}

class _SetPickerSheet extends StatefulWidget {
  const _SetPickerSheet({required this.sets});
  final List<SetInfo> sets;

  @override
  State<_SetPickerSheet> createState() => _SetPickerSheetState();
}

class _SetPickerSheetState extends State<_SetPickerSheet> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final f = _filter.trim().toLowerCase();
    final sets = f.isEmpty
        ? widget.sets
        : widget.sets.where((s) => s.name.toLowerCase().contains(f) || s.code.toLowerCase() == f).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            autofocus: true,
            decoration: InputDecoration(hintText: l10n.filterSetSearch, prefixIcon: const Icon(Icons.search_rounded)),
            onChanged: (v) => setState(() => _filter = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: sets.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return ListTile(
                  title: Text(l10n.filterAny),
                  onTap: () => Navigator.pop(context, const _SetChoice(null)),
                );
              }
              final s = sets[i - 1];
              return ListTile(
                title: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text([s.code.toUpperCase(), ?s.year?.toString()].join(' · ')),
                trailing: s.cardCount != null
                    ? Text(NumberFormat.decimalPattern().format(s.cardCount), style: TextStyle(color: muted))
                    : null,
                onTap: () => Navigator.pop(context, _SetChoice(s.code)),
              );
            },
          ),
        ),
      ],
    );
  }
}
