import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/database/catalog/catalog_constants.dart';
import '../../core/database/catalog/catalog_lookup.dart';
import '../../core/database/user/deck_formats.dart';
import '../../core/database/user/user_database.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/flippable_card_image.dart';
import '../../shared/widgets/mana_symbols.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/user_dialogs.dart';
import '../cards_search/search_labels.dart';
import '../cards_search/data/search_query.dart';
import 'data/deck_analysis.dart';
import 'data/deck_text.dart';
import 'deck_labels.dart';
import 'deck_providers.dart';
import 'widgets/add_cards_sheet.dart';
import 'widgets/deck_stats_view.dart';

class DeckDetailScreen extends ConsumerStatefulWidget {
  const DeckDetailScreen({super.key, required this.deckId});
  final int deckId;

  @override
  ConsumerState<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends ConsumerState<DeckDetailScreen> {
  DeckGrouping _grouping = DeckGrouping.type;
  bool _showStats = false;

  UserDatabase get _db => ref.read(userDatabaseProvider);

  Future<void> _menu(String action, Deck deck, DeckAnalysis? analysis) async {
    final l10n = context.l10n;
    switch (action) {
      case 'rename':
        final name = await showTextInputDialog(context, title: l10n.rename, initial: deck.name);
        if (name != null) await _db.updateDeck(deck.id, name: name);
      case 'format':
        final format = await showModalBottomSheet<String>(
          context: context,
          showDragHandle: true,
          builder: (context) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final f in kDeckFormats)
                  ListTile(
                    title: Text(deckFormatName(context, f)),
                    trailing: f == deck.format ? const Icon(Icons.check_rounded) : null,
                    onTap: () => Navigator.pop(context, f),
                  ),
              ],
            ),
          ),
        );
        if (format != null) await _db.updateDeck(deck.id, format: format);
      case 'import':
        await _importText(deck);
      case 'export':
        if (analysis == null) return;
        final text = exportDeckText([for (final e in analysis.entries) (e.row, e.card)]);
        await Clipboard.setData(ClipboardData(text: text));
        if (mounted) _snack(l10n.deckCopied);
      case 'delete':
        if (await confirmDelete(context, l10n.deleteDeckConfirm(deck.name))) {
          await _db.deleteDeck(deck.id);
          if (mounted) context.pop();
        }
    }
  }

  Future<void> _importText(Deck deck) async {
    final l10n = context.l10n;
    final text = await showDeckImportDialog(context);
    if (text == null) return;
    final parsed = parseDeckText(text);
    final handle = await ref.read(catalogProvider.future);
    if (handle == null) return;
    final notFound = <String>[...parsed.unparsed];
    var added = 0;
    for (final line in parsed.lines) {
      CatalogCard? card;
      if (line.setCode != null && line.collectorNumber != null) {
        card = await handle.db.cardBySetNumber(line.setCode!, line.collectorNumber!);
      }
      card ??= await handle.db.cardByName(line.name);
      if (card == null) {
        notFound.add(line.name);
        continue;
      }
      await _db.addCardToDeck(deck.id, refOf(card),
          board: line.board, finish: line.finish, quantity: line.quantity);
      added += line.quantity;
    }
    if (!mounted) return;
    if (notFound.isEmpty) {
      _snack(l10n.importDone(added));
    } else {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.importDone(added)),
          content: SingleChildScrollView(child: Text('${l10n.importNotFound}\n\n${notFound.join('\n')}')),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
    }
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deck = ref.watch(deckProvider(widget.deckId)).value;
    final analysis = ref.watch(deckAnalysisProvider(widget.deckId)).value;
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;

    if (deck == null) return const Scaffold(body: SizedBox.shrink());

    return Scaffold(
      appBar: AppBar(
        title: Text(deck.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            onSelected: (a) => _menu(a, deck, analysis),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
              PopupMenuItem(value: 'format', child: Text(l10n.deckFormat)),
              PopupMenuItem(value: 'import', child: Text(l10n.importText)),
              PopupMenuItem(value: 'export', child: Text(l10n.exportText)),
              PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddCardsSheet(context, deck: deck),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addCards),
      ),
      body: analysis == null
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _DeckHeader(deck: deck, analysis: analysis)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: SegmentedButton<bool>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(value: false, label: Text(l10n.deckCards)),
                              ButtonSegment(value: true, label: Text(l10n.statistics)),
                            ],
                            selected: {_showStats},
                            onSelectionChanged: (s) => setState(() => _showStats = s.first),
                          ),
                        ),
                        if (!_showStats)
                          PopupMenuButton<DeckGrouping>(
                            tooltip: l10n.groupBy,
                            icon: const Icon(Icons.view_agenda_outlined),
                            onSelected: (g) => setState(() => _grouping = g),
                            itemBuilder: (_) => [
                              for (final g in DeckGrouping.values)
                                CheckedPopupMenuItem(value: g, checked: g == _grouping, child: Text(l10n.grouping(g))),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                if (_showStats)
                  SliverToBoxAdapter(child: DeckStatsView(analysis: analysis))
                else if (analysis.entries.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: PlaceholderView(icon: Icons.style_outlined, message: l10n.deckEmptyHint),
                  )
                else
                  ..._cardSections(context, analysis, italian),
                const SliverToBoxAdapter(child: SizedBox(height: 96)),
              ],
            ),
    );
  }

  List<Widget> _cardSections(BuildContext context, DeckAnalysis analysis, bool italian) {
    final l10n = context.l10n;
    final sections = <(String, List<DeckEntry>)>[];
    List<DeckEntry> board(DeckBoard b) => analysis.entries.where((e) => e.row.board == b).toList();

    final commander = board(DeckBoard.commander);
    if (commander.isNotEmpty) sections.add((l10n.boardName(DeckBoard.commander), commander));
    final groups = <String, List<DeckEntry>>{};
    final order = <String, int>{};
    for (final e in board(DeckBoard.main)) {
      final (key, rank) = groupOf(l10n, _grouping, e);
      (groups[key] ??= []).add(e);
      order[key] = rank;
    }
    final keys = groups.keys.toList()..sort((a, b) => order[a]!.compareTo(order[b]!));
    for (final k in keys) {
      sections.add((k, groups[k]!));
    }
    for (final b in [DeckBoard.sideboard, DeckBoard.maybeboard]) {
      final rows = board(b);
      if (rows.isNotEmpty) sections.add((l10n.boardName(b), rows));
    }

    return [
      for (final (title, rows) in sections) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text(
              '${title.toUpperCase()}  ${rows.fold(0, (s, e) => s + e.quantity)}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
        SliverList.list(
          children: [
            for (final e in rows
              ..sort((a, b) => (a.card?.cmc ?? 0).compareTo(b.card?.cmc ?? 0) != 0
                  ? (a.card?.cmc ?? 0).compareTo(b.card?.cmc ?? 0)
                  : (a.card?.name ?? '').compareTo(b.card?.name ?? '')))
              _DeckCardRow(entry: e, italian: italian, deckId: widget.deckId),
          ],
        ),
      ],
    ];
  }
}

CardRef refOf(CatalogCard card) => CardRef(
      scryfallUuid: card.scryfallUuid,
      oracleUuid: card.oracleUuid,
      setCode: card.setCode,
      collectorNumber: card.collectorNumber,
    );

/// Gruppo e ordine di una carta del main secondo il raggruppamento scelto.
(String, int) groupOf(AppLocalizations l10n, DeckGrouping grouping, DeckEntry e) {
  final card = e.card;
  switch (grouping) {
    case DeckGrouping.type:
      final type = mainType(card?.typeLine ?? '');
      return (type == null ? l10n.typeOther : l10n.cardType(type), type?.index ?? 99);
    case DeckGrouping.cmc:
      if (card == null || card.isLand) return (l10n.typeLand, 99);
      final cmc = card.cmc.floor().clamp(0, kCurveBuckets - 1);
      return (cmc == kCurveBuckets - 1 ? l10n.manaValueN('$cmc+') : l10n.manaValueN('$cmc'), cmc);
    case DeckGrouping.color:
      if (card == null || card.isLand) return (l10n.typeLand, 99);
      final colors = MtgColor.values.where((c) => card.colors & c.bit != 0).toList();
      if (colors.isEmpty) return (l10n.filterColorless, 6);
      if (colors.length > 1) return (l10n.colorMulticolor, 5);
      return (l10n.colorName(colors.single), colors.single.index);
    case DeckGrouping.category:
      final category = e.row.category;
      return category == null ? (l10n.noCategory, 999) : (category, category.toLowerCase().codeUnitAt(0));
  }
}

/// Tipo principale per il raggruppamento (le creature artefatto sono creature, ecc.).
CardType? mainType(String typeLine) {
  final front = typeLine.split(' // ').first;
  for (final t in const [
    CardType.creature,
    CardType.planeswalker,
    CardType.battle,
    CardType.instant,
    CardType.sorcery,
    CardType.artifact,
    CardType.enchantment,
    CardType.land,
  ]) {
    if (front.contains(t.typeLine)) return t;
  }
  return null;
}

class _DeckHeader extends StatelessWidget {
  const _DeckHeader({required this.deck, required this.analysis});
  final Deck deck;
  final DeckAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final expected = commanderDeckSize(deck.format) ?? (deck.format == kCasualFormat ? null : 60);
    final o = analysis.ownershipCounts;

    Widget dot(Color color, int count, String tooltip) => Tooltip(
          message: tooltip,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            OwnershipDot(color: color),
            const SizedBox(width: 4),
            Text('$count', style: const TextStyle(fontWeight: FontWeight.w600).tabular),
            const SizedBox(width: 12),
          ]),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${deckFormatName(context, deck.format)} · '
                      '${analysis.playableCount}${expected != null ? '/$expected' : ''} ${l10n.cardsWord}',
                      style: TextStyle(color: muted).tabular,
                    ),
                  ),
                  Text(
                    formatEuro(analysis.valueCents, locale),
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700).tabular,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(children: [
                dot(AppColors.positive, o[Ownership.exact]!, l10n.ownedExact),
                dot(AppColors.warning, o[Ownership.otherPrinting]!, l10n.ownedOther),
                dot(AppColors.negative, o[Ownership.missing]!, l10n.ownedMissing),
              ]),
              if (analysis.missingCards > 0) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.missingToComplete(analysis.missingCards, formatEuro(analysis.missingCostCents, locale)),
                  style: TextStyle(color: muted, fontSize: 13).tabular,
                ),
              ],
              if (analysis.issues.isNotEmpty) ...[
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _showIssues(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(children: [
                      const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.deckIssuesCount(analysis.issues.length))),
                      const Icon(Icons.chevron_right_rounded),
                    ]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showIssues(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              for (final issue in analysis.issues)
                ListTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                  title: Text(context.l10n.issueText(issue)),
                ),
            ],
          ),
        ),
      );
}

class OwnershipDot extends StatelessWidget {
  const OwnershipDot({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

Color ownershipColor(Ownership o) => switch (o) {
      Ownership.exact => AppColors.positive,
      Ownership.otherPrinting => AppColors.warning,
      Ownership.missing => AppColors.negative,
    };

class _DeckCardRow extends ConsumerWidget {
  const _DeckCardRow({required this.entry, required this.italian, required this.deckId});
  final DeckEntry entry;
  final bool italian;
  final int deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final card = entry.card;
    final name = card?.displayName(italian: italian) ?? context.l10n.cardNotFound;

    return InkWell(
      onTap: card == null
          ? null
          : () => context.push(Routes.card(card.oracleId, printingId: card.printingId, base: Routes.decks)),
      onLongPress: card == null
          ? null
          : () => showCardZoom(context, scryfallUuid: card.scryfallUuid, name: name, hasBack: card.hasBackImage),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 4, 8),
        child: Row(
          children: [
            OwnershipDot(color: ownershipColor(entry.ownership)),
            const SizedBox(width: 12),
            SizedBox(
              width: 22,
              child: Text('${entry.quantity}', style: const TextStyle(fontWeight: FontWeight.w700).tabular),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (entry.row.category != null || entry.missing > 0)
                    Text(
                      [
                        ?entry.row.category,
                        if (entry.missing > 0) context.l10n.missingCopies(entry.missing),
                      ].join(' · '),
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                ],
              ),
            ),
            ManaCost(card?.manaCost, size: 14),
            const SizedBox(width: 8),
            SizedBox(
              width: 64,
              child: Text(
                formatEuro(entry.totalCents, locale),
                textAlign: TextAlign.right,
                style: TextStyle(color: muted, fontSize: 13).tabular,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert_rounded, size: 20),
              onPressed: () => _actions(context, ref, name),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref, String name) async {
    final l10n = context.l10n;
    final db = ref.read(userDatabaseProvider);
    final row = entry.row;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(name, style: Theme.of(sheet).textTheme.titleMedium),
              trailing: QuantityStepper(
                quantity: row.quantity,
                onChanged: (q) {
                  db.setDeckCardQuantity(row.id, q);
                  Navigator.pop(sheet);
                },
              ),
            ),
            const Divider(),
            for (final b in DeckBoard.values)
              if (b != row.board)
                ListTile(
                  leading: Icon(boardIcon(b)),
                  title: Text(l10n.moveTo(l10n.boardName(b))),
                  onTap: () {
                    db.moveDeckCard(row.id, b);
                    Navigator.pop(sheet);
                  },
                ),
            ListTile(
              leading: const Icon(Icons.label_outline_rounded),
              title: Text(l10n.setCategory),
              onTap: () async {
                Navigator.pop(sheet);
                final category = await showTextInputDialog(context, title: l10n.setCategory, initial: row.category ?? '');
                await db.setDeckCardCategory(row.id, category);
              },
            ),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: Text(l10n.setAsCover),
              onTap: () {
                db.updateDeck(deckId, coverScryfallUuid: row.scryfallUuid);
                Navigator.pop(sheet);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: Theme.of(sheet).colorScheme.error),
              title: Text(l10n.removeFromDeck, style: TextStyle(color: Theme.of(sheet).colorScheme.error)),
              onTap: () {
                db.setDeckCardQuantity(row.id, 0);
                Navigator.pop(sheet);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialogo per incollare una lista in formato testo.
Future<String?> showDeckImportDialog(BuildContext context) async {
  final l10n = context.l10n;
  final controller = TextEditingController();
  final paste = await Clipboard.getData(Clipboard.kTextPlain);
  if (paste?.text != null && parseDeckText(paste!.text!).lines.isNotEmpty) controller.text = paste.text!;
  if (!context.mounted) return null;
  final text = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.importText),
      content: SizedBox(
        width: 400,
        child: TextField(
          controller: controller,
          maxLines: 12,
          minLines: 6,
          decoration: InputDecoration(hintText: l10n.importTextHint),
          style: const TextStyle(fontSize: 13),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.importAction)),
      ],
    ),
  );
  controller.dispose();
  return (text == null || text.trim().isEmpty) ? null : text;
}
