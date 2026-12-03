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
  late final TextEditingController _oracleText;
  late final TextEditingController _priceMin;
  late final TextEditingController _priceMax;
  int _lastCount = 0;

  static const _cmcMaxSlider = 10;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(searchQueryControllerProvider);
    _subtype = TextEditingController(text: _draft.subtype);
    _oracleText = TextEditingController(text: _draft.oracleText);
    _priceMin = TextEditingController(text: _centsToText(_draft.priceMinCents));
    _priceMax = TextEditingController(text: _centsToText(_draft.priceMaxCents));
  }

  @override
  void dispose() {
    for (final c in [_subtype, _oracleText, _priceMin, _priceMax]) {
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
    for (final c in [_subtype, _oracleText, _priceMin, _priceMax]) {
      c.clear();
    }
    _update(_draft.withoutFilters());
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
              _Section(l10n.filterTypes),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in CardType.values)
                    FilterChip(
                      label: Text(l10n.cardType(type)),
                      selected: _draft.types & type.bit != 0,
                      onSelected: (_) => _update(_draft.copyWith(types: _draft.types ^ type.bit)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _subtype,
                decoration: InputDecoration(labelText: l10n.filterSubtype, hintText: l10n.filterSubtypeHint),
                onChanged: (v) => setState(() => _draft = _draft.copyWith(subtype: v)),
              ),
              _Section(l10n.filterCmc),
              _CmcRange(
                min: _draft.cmcMin,
                max: _draft.cmcMax,
                sliderMax: _cmcMaxSlider,
                onChanged: (min, max) => _update(_draft.copyWith(cmcMin: () => min, cmcMax: () => max)),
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
              _Section(l10n.filterOracleText),
              TextField(
                controller: _oracleText,
                decoration: InputDecoration(hintText: l10n.filterOracleTextHint),
                onChanged: (v) => setState(() => _draft = _draft.copyWith(oracleText: v)),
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
