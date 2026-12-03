import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/database/catalog/catalog_lookup.dart';
import '../../core/database/user/user_database.dart';
import '../../core/services/file_transfer.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/card_image.dart';
import '../../shared/widgets/flippable_card_image.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/user_dialogs.dart';
import '../cards_search/search_labels.dart';
import 'collection_providers.dart';
import 'data/collection_csv.dart';
import 'item_labels.dart';

enum _ListSort { recent, name, value }

class ListDetailScreen extends ConsumerStatefulWidget {
  const ListDetailScreen({super.key, required this.listId});
  final int listId;

  @override
  ConsumerState<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends ConsumerState<ListDetailScreen> {
  _ListSort _sort = _ListSort.recent;
  String _filter = '';

  List<CollectionEntry> _visible(List<CollectionEntry> entries, bool italian) {
    final f = _filter.trim().toLowerCase();
    final result = [
      for (final e in entries)
        if (f.isEmpty ||
            (e.card?.name.toLowerCase().contains(f) ?? false) ||
            (e.card?.nameIt?.toLowerCase().contains(f) ?? false))
          e,
    ];
    switch (_sort) {
      case _ListSort.recent:
        break;
      case _ListSort.name:
        result.sort((a, b) => (a.card?.displayName(italian: italian) ?? '')
            .toLowerCase()
            .compareTo((b.card?.displayName(italian: italian) ?? '').toLowerCase()));
      case _ListSort.value:
        result.sort((a, b) => b.totalCents.compareTo(a.totalCents));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    final list = ref.watch(listProvider(widget.listId)).value;
    final entries = ref.watch(listEntriesProvider(widget.listId)).value;

    final totalCards = entries?.fold(0, (sum, e) => sum + e.item.quantity) ?? 0;
    final totalValue = entries?.fold(0, (sum, e) => sum + e.totalCents) ?? 0;
    final visible = entries == null ? const <CollectionEntry>[] : _visible(entries, italian);

    return Scaffold(
      appBar: AppBar(
        title: Text(list == null ? '' : listDisplayName(context, list)),
        actions: [
          IconButton(
            tooltip: l10n.statistics,
            onPressed: entries == null || entries.isEmpty ? null : () => _showStats(context, entries),
            icon: const Icon(Icons.insights_rounded),
          ),
          PopupMenuButton<String>(
            onSelected: (action) => action == 'export'
                ? _exportCsv(context, list, entries ?? const [])
                : _importCsv(context),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'import', child: Text(l10n.importCsv)),
              PopupMenuItem(value: 'export', enabled: entries?.isNotEmpty ?? false, child: Text(l10n.exportCsv)),
            ],
          ),
          PopupMenuButton<_ListSort>(
            tooltip: l10n.sortTitle,
            icon: const Icon(Icons.sort_rounded),
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(value: _ListSort.recent, checked: _sort == _ListSort.recent, child: Text(l10n.sortRecent)),
              CheckedPopupMenuItem(value: _ListSort.name, checked: _sort == _ListSort.name, child: Text(l10n.sortName)),
              CheckedPopupMenuItem(value: _ListSort.value, checked: _sort == _ListSort.value, child: Text(l10n.sortValue)),
            ],
          ),
        ],
      ),
      body: entries == null
          ? const Center(child: CircularProgressIndicator())
          : entries.isEmpty
              ? PlaceholderView(icon: Icons.inventory_2_outlined, message: l10n.listEmpty)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(l10n.cardsCount(totalCards), style: TextStyle(color: muted).tabular),
                          ),
                          Text(
                            formatEuro(totalValue, locale),
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700).tabular,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: l10n.filterInList,
                          prefixIcon: const Icon(Icons.filter_list_rounded),
                          isDense: true,
                        ),
                        onChanged: (v) => setState(() => _filter = v),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: visible.length,
                        itemBuilder: (context, i) => _EntryRow(entry: visible[i], italian: italian),
                      ),
                    ),
                  ],
                ),
    );
  }

  Future<void> _exportCsv(BuildContext context, UserList? list, List<CollectionEntry> entries) async {
    final name = list == null ? 'lista' : listDisplayName(context, list).toLowerCase().replaceAll(RegExp(r'\W+'), '-');
    await shareTextFile(
      fileName: datedFileName('mtg-$name', 'csv'),
      content: exportCollectionCsv(entries),
      mimeType: 'text/csv',
    );
  }

  /// Importa un CSV (Moxfield, ManaBox…) nella lista corrente.
  Future<void> _importCsv(BuildContext context) async {
    final l10n = context.l10n;
    final text = await pickTextFile(extensions: const ['csv', 'txt']);
    if (text == null) return;
    final parsed = parseCollectionCsv(text);
    final handle = await ref.read(catalogProvider.future);
    if (handle == null) return;
    final db = ref.read(userDatabaseProvider);
    final byId = await handle.db.cardsByUuid(parsed.rows.map((r) => r.scryfallId).nonNulls);
    var imported = 0;
    final notFound = <String>[];
    for (final row in parsed.rows) {
      var card = row.scryfallId == null ? null : byId[row.scryfallId];
      if (card == null && row.setCode != null && row.collectorNumber != null) {
        card = await handle.db.cardBySetNumber(row.setCode!, row.collectorNumber!);
      }
      if (card == null && row.name.isNotEmpty) card = await handle.db.cardByName(row.name);
      if (card == null) {
        notFound.add(row.name.isEmpty ? (row.scryfallId ?? '?') : row.name);
        continue;
      }
      await db.addToList(
        widget.listId,
        CardRef(
          scryfallUuid: card.scryfallUuid,
          oracleUuid: card.oracleUuid,
          setCode: card.setCode,
          collectorNumber: card.collectorNumber,
        ),
        quantity: row.quantity,
        finish: row.finish,
        condition: row.condition,
        language: row.language,
      );
      imported += row.quantity;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.importDone(imported)),
        content: notFound.isEmpty
            ? null
            : SingleChildScrollView(child: Text('${l10n.importNotFound}\n\n${notFound.join('\n')}')),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  void _showStats(BuildContext context, List<CollectionEntry> entries) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(heightFactor: 0.8, child: _StatsSheet(entries: entries)),
    );
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.entry, required this.italian});
  final CollectionEntry entry;
  final bool italian;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final item = entry.item;
    final card = entry.card;
    final db = ref.read(userDatabaseProvider);
    final name = card?.displayName(italian: italian) ?? l10n.cardNotFound;
    final details = [
      '${item.setCode.toUpperCase()} #${item.collectorNumber}',
      if (item.finish != CardFinish.nonfoil) l10n.finishName(item.finish),
      item.condition.name.toUpperCase(),
      item.language.toUpperCase(),
    ].join(' · ');

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.85),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => db.setListItemQuantity(item.id, 0),
      child: InkWell(
        onTap: () => _editItem(context, ref, entry, name),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
          child: Row(
            children: [
              GestureDetector(
                onTap: card == null
                    ? null
                    : () => showCardZoom(context, scryfallUuid: item.scryfallUuid, name: name, hasBack: card.hasBackImage),
                child: SizedBox(
                  width: 44,
                  child: CardImage(scryfallUuid: item.scryfallUuid, name: '', size: ScryfallImageSize.small),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: muted, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(
                      formatEuro(entry.totalCents, locale),
                      style: TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600).tabular,
                    ),
                  ],
                ),
              ),
              QuantityStepper(
                quantity: item.quantity,
                onChanged: (q) => db.setListItemQuantity(item.id, q),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editItem(BuildContext context, WidgetRef ref, CollectionEntry entry, String name) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => _EditItemSheet(entry: entry, name: name, hostContext: context),
      );
}

/// Modifica di finitura, condizione e lingua di una riga; apertura scheda; eliminazione.
class _EditItemSheet extends ConsumerStatefulWidget {
  const _EditItemSheet({required this.entry, required this.name, required this.hostContext});
  final CollectionEntry entry;
  final String name;
  final BuildContext hostContext;

  @override
  ConsumerState<_EditItemSheet> createState() => _EditItemSheetState();
}

class _EditItemSheetState extends ConsumerState<_EditItemSheet> {
  late CardFinish _finish = widget.entry.item.finish;
  late CardCondition _condition = widget.entry.item.condition;
  late String _language = widget.entry.item.language;

  Future<void> _save() async {
    await ref.read(userDatabaseProvider).updateListItemAttributes(
          widget.entry.item.id,
          finish: _finish,
          condition: _condition,
          language: _language,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = widget.entry.card;

    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.name, style: Theme.of(context).textTheme.titleMedium),
            label(l10n.finish),
            SegmentedButton<CardFinish>(
              showSelectedIcon: false,
              segments: [for (final f in CardFinish.values) ButtonSegment(value: f, label: Text(l10n.finishName(f)))],
              selected: {_finish},
              onSelectionChanged: (s) => setState(() => _finish = s.first),
            ),
            label(l10n.condition),
            Wrap(
              spacing: 8,
              children: [
                for (final c in CardCondition.values)
                  ChoiceChip(
                    label: Text(c.name.toUpperCase()),
                    tooltip: l10n.conditionName(c),
                    selected: _condition == c,
                    onSelected: (_) => setState(() => _condition = c),
                  ),
              ],
            ),
            label(l10n.language),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final lang in kCardLanguages)
                  ChoiceChip(
                    label: Text(lang.toUpperCase()),
                    selected: _language == lang,
                    onSelected: (_) => setState(() => _language = lang),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (card != null)
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.hostContext.push(Routes.card(card.oracleId, printingId: card.printingId, base: Routes.collection));
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(l10n.previewOpen),
                  ),
                const Spacer(),
                FilledButton(onPressed: _save, child: Text(l10n.save)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Valore per set e per rarità.
class _StatsSheet extends StatelessWidget {
  const _StatsSheet({required this.entries});
  final List<CollectionEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);

    final bySet = <String, (String, int, int)>{};
    final byRarity = <String, (int, int)>{};
    for (final e in entries) {
      final setKey = e.item.setCode;
      final setName = e.card?.setName ?? setKey.toUpperCase();
      final s = bySet[setKey] ?? (setName, 0, 0);
      bySet[setKey] = (s.$1, s.$2 + e.item.quantity, s.$3 + e.totalCents);
      final rarity = e.card?.rarity ?? 'special';
      final r = byRarity[rarity] ?? (0, 0);
      byRarity[rarity] = (r.$1 + e.item.quantity, r.$2 + e.totalCents);
    }
    final sets = bySet.values.toList()..sort((a, b) => b.$3.compareTo(a.$3));
    final rarities = byRarity.entries.toList()..sort((a, b) => b.value.$2.compareTo(a.value.$2));

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
          child: Text(
            text.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(color: muted, letterSpacing: 1.1, fontWeight: FontWeight.w600),
          ),
        );
    Widget row(String title, int count, int cents) => ListTile(
          dense: true,
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(l10n.cardsCount(count)),
          trailing: Text(formatEuro(cents, locale), style: const TextStyle(fontWeight: FontWeight.w600).tabular),
        );

    return ListView(
      children: [
        header(l10n.byRarity),
        for (final r in rarities) row(l10n.rarityName(r.key), r.value.$1, r.value.$2),
        header(l10n.bySet),
        for (final s in sets) row(s.$1, s.$2, s.$3),
        const SizedBox(height: 16),
      ],
    );
  }
}
