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
import '../../core/services/file_transfer.dart';
import '../collection/data/collection_csv.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../shared/widgets/card_image.dart';
import '../../shared/widgets/mana_symbols.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../../shared/widgets/set_icon.dart';
import '../../shared/widgets/user_dialogs.dart';
import '../cards_search/search_labels.dart';
import '../cards_search/data/search_query.dart';
import 'data/deck_analysis.dart';
import 'data/deck_csv.dart';
import 'data/deck_text.dart';
import 'deck_labels.dart';
import 'deck_providers.dart';
import 'widgets/add_cards_sheet.dart';
import 'widgets/deck_card_sheet.dart';
import 'widgets/deck_stats_view.dart';
import 'widgets/folder_picker.dart';

class DeckDetailScreen extends ConsumerStatefulWidget {
  const DeckDetailScreen({super.key, required this.deckId});
  final int deckId;

  @override
  ConsumerState<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends ConsumerState<DeckDetailScreen> {
  DeckGrouping _grouping = DeckGrouping.type;
  bool _showStats = false;

  /// Selezione multipla (pressione prolungata su una carta): righe selezionate e ordine a schermo.
  final Set<int> _selected = {};
  List<int> _orderedIds = const [];
  bool get _selecting => _selected.isNotEmpty;

  void _toggle(int rowId) => setState(() => _selected.contains(rowId) ? _selected.remove(rowId) : _selected.add(rowId));

  void _clearSelection() => setState(_selected.clear);

  Future<void> _bulkMove() async {
    final l10n = context.l10n;
    final board = await showModalBottomSheet<DeckBoard>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final b in [DeckBoard.main, DeckBoard.sideboard, DeckBoard.maybeboard, DeckBoard.commander])
              ListTile(
                leading: Icon(boardIcon(b)),
                title: Text(l10n.moveTo(l10n.boardName(b))),
                onTap: () => Navigator.pop(context, b),
              ),
          ],
        ),
      ),
    );
    if (board == null) return;
    HapticFeedback.selectionClick();
    await _db.moveDeckCards(_selected.toList(), board);
    if (mounted) _clearSelection();
  }

  Future<void> _bulkTags() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => _BulkTagSheet(deckId: widget.deckId, rowIds: _selected.toSet()),
      );

  Future<void> _bulkDelete() async {
    if (!await confirmDelete(context, context.l10n.removeSelectedConfirm(_selected.length))) return;
    await _db.deleteDeckCards(_selected.toList());
    if (mounted) _clearSelection();
  }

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
      case 'importCsv':
        await _importCsv(deck);
      case 'exportCsv':
        if (analysis == null) return;
        await shareTextFile(
          fileName: datedFileName('mtg-${deck.name.toLowerCase().replaceAll(RegExp(r'\W+'), '-')}', 'csv'),
          content: exportDeckCsv(analysis.entries),
          mimeType: 'text/csv',
        );
      case 'duplicate':
        final copy = await _db.duplicateDeck(deck.id, name: l10n.deckCopyName(deck.name));
        if (mounted) context.go(Routes.deck(copy));
      case 'folder':
        final target = await showFolderPicker(context, ref, title: l10n.moveToFolder, current: deck.folderId);
        if (target != null) await _db.moveDecks([deck.id], target.id);
      case 'delete':
        if (await confirmDelete(context, l10n.deleteDeckConfirm(deck.name))) {
          await _db.deleteDeck(deck.id);
          if (mounted) context.pop();
        }
    }
  }

  Future<void> _importText(Deck deck) async {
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
    _showImportResult(added, notFound);
  }

  /// Importa un CSV di mazzo (Moxfield, ManaBox, Archidekt… o esportato dall'app).
  Future<void> _importCsv(Deck deck) async {
    final text = await pickTextFile(extensions: const ['csv', 'txt']);
    if (text == null) return;
    final parsed = parseCollectionCsv(text);
    final handle = await ref.read(catalogProvider.future);
    if (handle == null) return;
    final byId = await handle.db.cardsByUuid(parsed.rows.map((r) => r.scryfallId).nonNulls);
    final notFound = <String>[];
    var added = 0;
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
      await _db.addCardToDeck(deck.id, refOf(card),
          board: parseDeckBoard(row.board), finish: row.finish, quantity: row.quantity, tags: row.tags);
      added += row.quantity;
    }
    _showImportResult(added, notFound);
  }

  Future<void> _showImportResult(int added, List<String> notFound) async {
    final l10n = context.l10n;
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
    final grid = ref.watch(deckGridViewProvider);

    if (deck == null) return const Scaffold(body: SizedBox.shrink());

    // Le righe unite o rimosse escono dalla selezione.
    if (analysis != null && _selecting) {
      final existing = {for (final e in analysis.entries) e.row.id};
      _selected.removeWhere((id) => !existing.contains(id));
    }

    final selectionBar = AppBar(
      leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: _clearSelection),
      title: Text(l10n.selectedCards(_selected.length)),
      actions: [
        IconButton(
          tooltip: l10n.selectAll,
          icon: const Icon(Icons.select_all_rounded),
          onPressed: () => setState(() => _selected.addAll(_orderedIds)),
        ),
        IconButton(tooltip: l10n.moveSelection, icon: const Icon(Icons.swap_horiz_rounded), onPressed: _bulkMove),
        IconButton(tooltip: l10n.tagsTitle, icon: const Icon(Icons.sell_outlined), onPressed: _bulkTags),
        IconButton(
          tooltip: l10n.removeFromDeck,
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: _bulkDelete,
        ),
      ],
    );

    final normalBar = AppBar(
      title: Text(deck.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        PopupMenuButton<String>(
          onSelected: (a) => _menu(a, deck, analysis),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
            PopupMenuItem(value: 'format', child: Text(l10n.deckFormat)),
            PopupMenuItem(value: 'duplicate', child: Text(l10n.duplicate)),
            PopupMenuItem(value: 'folder', child: Text(l10n.moveToFolder)),
            PopupMenuItem(value: 'import', child: Text(l10n.importText)),
            PopupMenuItem(value: 'export', child: Text(l10n.exportText)),
            PopupMenuItem(value: 'importCsv', child: Text(l10n.importCsv)),
            PopupMenuItem(value: 'exportCsv', child: Text(l10n.exportCsv)),
            PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
          ],
        ),
      ],
    );

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clearSelection();
      },
      child: Scaffold(
        appBar: _selecting ? selectionBar : normalBar,
        floatingActionButton: _selecting
            ? null
            : FloatingActionButton.extended(
                onPressed: () => showAddCardsSheet(context, deck: deck),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addCards),
              ),
        body: analysis == null
            ? const Center(child: CircularProgressIndicator())
            : CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _DeckHeader(
                      deck: deck,
                      analysis: analysis,
                      showStats: _showStats,
                      onShowStats: (v) => setState(() => _showStats = v),
                      actions: [
                        if (!_showStats) ...[
                          IconButton(
                            tooltip: grid ? l10n.viewAsList : l10n.viewAsGrid,
                            icon: Icon(grid ? Icons.view_list_rounded : Icons.grid_view_rounded, size: 22),
                            onPressed: () => ref.read(deckGridViewProvider.notifier).toggle(),
                          ),
                          PopupMenuButton<DeckGrouping>(
                            tooltip: l10n.groupBy,
                            icon: const Icon(Icons.sort_rounded, size: 22),
                            onSelected: (g) => setState(() => _grouping = g),
                            itemBuilder: (_) => [
                              for (final g in DeckGrouping.values)
                                CheckedPopupMenuItem(value: g, checked: g == _grouping, child: Text(l10n.grouping(g))),
                            ],
                          ),
                        ],
                      ],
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
                    ..._cardSections(context, analysis, italian, grid),
                  const SliverToBoxAdapter(child: SizedBox(height: 96)),
                ],
              ),
      ),
    );
  }

  List<Widget> _cardSections(BuildContext context, DeckAnalysis analysis, bool italian, bool grid) {
    final l10n = context.l10n;
    final sections = <_Section>[];
    List<DeckEntry> board(DeckBoard b) => analysis.entries.where((e) => e.row.board == b).toList();
    Widget boardLeading(DeckBoard b) => Icon(boardIcon(b), size: 16);

    final commander = board(DeckBoard.commander);
    if (commander.isNotEmpty) {
      sections.add(_Section(l10n.boardName(DeckBoard.commander), commander, boardLeading(DeckBoard.commander)));
    }
    final groups = <String, List<DeckEntry>>{};
    final order = <String, int>{};
    final leading = <String, DeckGroup>{};
    for (final e in board(DeckBoard.main)) {
      for (final g in groupsOf(l10n, _grouping, e)) {
        (groups[g.label] ??= []).add(e);
        order[g.label] = g.rank;
        leading[g.label] = g;
      }
    }
    final keys = groups.keys.toList()
      ..sort((a, b) => order[a] != order[b] ? order[a]!.compareTo(order[b]!) : a.toLowerCase().compareTo(b.toLowerCase()));
    for (final k in keys) {
      final g = leading[k]!;
      sections.add(_Section(
        k,
        groups[k]!,
        g.symbol != null
            ? ManaSymbol(g.symbol!, size: 16)
            : g.tag != null
                ? OwnershipDot(color: tagColor(g.tag!), size: 9)
                : null,
      ));
    }
    for (final b in [DeckBoard.sideboard, DeckBoard.maybeboard]) {
      final rows = board(b);
      if (rows.isNotEmpty) sections.add(_Section(l10n.boardName(b), rows, boardLeading(b)));
    }

    for (final section in sections) {
      _sort(section.rows);
    }

    // Ordine di scorrimento nell'anteprima: come a schermo, senza ripetere le carte con più tag.
    final seen = <int>{};
    final ordered = [
      for (final section in sections)
        for (final e in section.rows)
          if (seen.add(e.row.id)) e,
    ];
    final ids = [for (final e in ordered) e.row.id];
    _orderedIds = ids;
    final issueOracles = {for (final i in analysis.issues) ?i.oracleUuid};
    // In selezione il tocco seleziona/deseleziona; altrimenti apre l'anteprima.
    void open(DeckEntry e) => _selecting
        ? _toggle(e.row.id)
        : showDeckCardSheet(context, deckId: widget.deckId, rowIds: ids, initialIndex: ids.indexOf(e.row.id));
    void select(DeckEntry e) {
      HapticFeedback.selectionClick();
      _toggle(e.row.id);
    }

    final locale = Localizations.localeOf(context);
    return [
      for (final section in sections)
        SliverMainAxisGroup(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _SectionBanner(
                title: section.title,
                count: section.rows.fold<int>(0, (s, e) => s + e.quantity),
                price: formatEuro(section.rows.fold<int>(0, (s, e) => s + e.totalCents), locale),
                leading: section.leading,
              ),
            ),
            if (grid)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 130,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: kCardAspectRatio,
                  ),
                  itemCount: section.rows.length,
                  itemBuilder: (context, i) => _DeckCardTile(
                    entry: section.rows[i],
                    italian: italian,
                    hasIssues: issueOracles.contains(section.rows[i].row.oracleUuid),
                    selected: _selected.contains(section.rows[i].row.id),
                    onTap: open,
                    onLongPress: select,
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: section.rows.length,
                itemBuilder: (context, i) => _DeckCardRow(
                  entry: section.rows[i],
                  italian: italian,
                  hasIssues: issueOracles.contains(section.rows[i].row.oracleUuid),
                  showDivider: i < section.rows.length - 1,
                  selected: _selected.contains(section.rows[i].row.id),
                  onTap: open,
                  onLongPress: select,
                ),
              ),
          ],
        ),
    ];
  }

  static void _sort(List<DeckEntry> rows) => rows.sort((a, b) => (a.card?.cmc ?? 0).compareTo(b.card?.cmc ?? 0) != 0
        ? (a.card?.cmc ?? 0).compareTo(b.card?.cmc ?? 0)
        : (a.card?.name ?? '').compareTo(b.card?.name ?? ''));
}

CardRef refOf(CatalogCard card) => CardRef(
      scryfallUuid: card.scryfallUuid,
      oracleUuid: card.oracleUuid,
      setCode: card.setCode,
      collectorNumber: card.collectorNumber,
    );

/// Gruppo di carte del main: etichetta, ordine ed eventuale simbolo da mostrare nel banner
/// (simbolo di mana per valore di mana e colore, pallino colorato per i tag).
typedef DeckGroup = ({String label, int rank, String? symbol, String? tag});

/// Gruppi di una carta del main secondo il raggruppamento scelto.
/// Per i tag una carta compare in ciascuno dei suoi tag.
List<DeckGroup> groupsOf(AppLocalizations l10n, DeckGrouping grouping, DeckEntry e) {
  final card = e.card;
  DeckGroup g(String label, int rank, {String? symbol, String? tag}) =>
      (label: label, rank: rank, symbol: symbol, tag: tag);
  switch (grouping) {
    case DeckGrouping.type:
      final type = mainType(card?.typeLine ?? '');
      return [g(type == null ? l10n.typeOther : l10n.cardType(type), type?.index ?? 99)];
    case DeckGrouping.cmc:
      if (card == null || card.isLand) return [g(l10n.typeLand, 99)];
      final cmc = card.cmc.floor().clamp(0, kCurveBuckets - 1);
      return [
        g(cmc == kCurveBuckets - 1 ? l10n.manaValueN('$cmc+') : l10n.manaValueN('$cmc'), cmc, symbol: '$cmc'),
      ];
    case DeckGrouping.color:
      if (card == null || card.isLand) return [g(l10n.typeLand, 99)];
      final colors = MtgColor.values.where((c) => card.colors & c.bit != 0).toList();
      if (colors.isEmpty) return [g(l10n.filterColorless, 6, symbol: 'C')];
      if (colors.length > 1) return [g(l10n.colorMulticolor, 5)];
      return [g(l10n.colorName(colors.single), colors.single.index, symbol: colors.single.symbol)];
    case DeckGrouping.category:
      final tags = e.row.tags;
      return tags.isEmpty ? [g(l10n.noCategory, 1)] : [for (final t in tags) g(t, 0, tag: t)];
  }
}

class _Section {
  _Section(this.title, this.rows, this.leading);
  final String title;
  final List<DeckEntry> rows;
  final Widget? leading;
}

/// Banner di sezione, fisso in alto mentre si scorre la sezione: simbolo, titolo,
/// numero di carte e valore della sezione.
class _SectionBanner extends SliverPersistentHeaderDelegate {
  const _SectionBanner({required this.title, required this.count, required this.price, this.leading});
  final String title;
  final int count;
  final String price;
  final Widget? leading;

  static const _height = 34.0;

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        border: Border(
          top: BorderSide(color: scheme.outline.withValues(alpha: 0.5), width: 0.5),
          bottom: BorderSide(color: scheme.outline.withValues(alpha: 0.5), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            IconTheme.merge(data: IconThemeData(color: muted), child: leading!),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.9),
            ),
          ),
          const SizedBox(width: 8),
          Text('$count', style: TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600).tabular),
          const Spacer(),
          Text(price, style: TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600).tabular),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_SectionBanner old) =>
      old.title != title || old.count != count || old.price != price || old.leading != leading;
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

/// Intestazione del mazzo in un'unica sezione: formato e carte, valore, possesso,
/// avviso sui problemi e selettore Carte/Statistiche con le azioni della vista.
class _DeckHeader extends StatelessWidget {
  const _DeckHeader({
    required this.deck,
    required this.analysis,
    required this.showStats,
    required this.onShowStats,
    required this.actions,
  });
  final Deck deck;
  final DeckAnalysis analysis;
  final bool showStats;
  final ValueChanged<bool> onShowStats;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final expected = commanderDeckSize(deck.format) ?? (deck.format == kCasualFormat ? null : 60);
    final count = analysis.playableCount;
    final o = analysis.ownershipCounts;
    final countOk = expected == null || count == expected;

    Widget ownership(Ownership kind, String label, {String? extra}) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OwnershipDot(color: ownershipColor(kind), size: 8),
            const SizedBox(width: 6),
            Text('${o[kind]}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13).tabular),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: muted, fontSize: 13)),
            if (extra != null) Text(' · $extra', style: TextStyle(color: muted, fontSize: 13).tabular),
          ],
        );

    Widget tab(String label, bool value) {
      final active = showStats == value;
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: active ? null : () => onShowStats(value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? scheme.onSurface : muted,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 2.5,
                width: active ? 28 : 0,
                decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(2)),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deckFormatName(context, deck.format).toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: muted,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      expected == null ? l10n.cardsCount(count) : l10n.deckCardCount(count, expected),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: countOk ? scheme.onSurface : AppColors.warning,
                      ).tabular,
                    ),
                  ],
                ),
              ),
              Text(
                formatEuro(analysis.valueCents, locale),
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700).tabular,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.ownershipLegend), duration: const Duration(seconds: 4))),
            child: Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                ownership(Ownership.exact, l10n.ownedShortExact),
                if (o[Ownership.otherPrinting]! > 0) ownership(Ownership.otherPrinting, l10n.ownedShortOther),
                ownership(
                  Ownership.missing,
                  l10n.ownedShortMissing,
                  extra: analysis.missingCostCents > 0 ? '≈ ${formatEuro(analysis.missingCostCents, locale)}' : null,
                ),
              ],
            ),
          ),
        ),
        if (analysis.issues.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Material(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _showIssues(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Row(children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.deckIssuesShort(analysis.issues.length),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 20),
                  ]),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
          child: Row(
            children: [
              tab(l10n.deckCards, false),
              const SizedBox(width: 16),
              tab(l10n.statistics, true),
              const Spacer(),
              ...actions,
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outline.withValues(alpha: 0.6)),
      ],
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

/// Riga della lista: illustrazione grande (con quantità), nome e costo; sotto simbolo del set
/// (colorato per rarità), pallino di possesso, tag e prezzo. Le righe con problemi di formato
/// hanno una barra laterale e uno sfondo appena tinto; quelle selezionate sono evidenziate.
class _DeckCardRow extends StatelessWidget {
  const _DeckCardRow({
    required this.entry,
    required this.italian,
    required this.hasIssues,
    required this.showDivider,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });
  final DeckEntry entry;
  final bool italian;
  final bool hasIssues;
  final bool showDivider;
  final bool selected;
  final ValueChanged<DeckEntry> onTap;
  final ValueChanged<DeckEntry> onLongPress;

  static const _artWidth = 76.0;
  static const _artHeight = 54.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final card = entry.card;
    final name = card?.displayName(italian: italian) ?? context.l10n.cardNotFound;

    final art = card == null
        ? Container(
            width: _artWidth,
            height: _artHeight,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.help_outline_rounded, color: muted, size: 20),
          )
        : CardArt(scryfallUuid: card.scryfallUuid, width: _artWidth, height: _artHeight);

    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.16)
          : hasIssues
              ? AppColors.warning.withValues(alpha: 0.07)
              : Colors.transparent,
      child: InkWell(
        onTap: () => onTap(entry),
        onLongPress: () => onLongPress(entry),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: selected ? scheme.primary : (hasIssues ? AppColors.warning : Colors.transparent),
                width: 3,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(5, 0, 12, 0),
          // Separatore sottile: le righe restano leggere.
          foregroundDecoration: showDivider
              ? BoxDecoration(
                  border: Border(bottom: BorderSide(color: scheme.outline.withValues(alpha: 0.35), width: 0.5)),
                )
              : null,
          height: 62,
          child: Row(
            children: [
              Stack(
                children: [
                  art,
                  if (entry.quantity > 1)
                    Positioned(
                      left: 3,
                      bottom: 3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '×${entry.quantity}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ).tabular,
                        ),
                      ),
                    ),
                  if (selected)
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(Icons.check_circle_rounded, color: scheme.onPrimary, size: 26),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.2),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ManaCost(card?.manaCost, size: 14),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        SetIcon(uri: card?.setIconUri, rarity: card?.rarity, size: 15),
                        const SizedBox(width: 5),
                        OwnershipDot(color: ownershipColor(entry.ownership), size: 8),
                        const SizedBox(width: 8),
                        Expanded(child: _TagPills(entry.row.tags)),
                        const SizedBox(width: 6),
                        Text(
                          formatEuro(entry.totalCents, locale),
                          style: TextStyle(color: muted, fontSize: 12, height: 1.2).tabular,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tag come etichette colorate su una riga: quelle che non ci stanno diventano "+N".
class _TagPills extends StatelessWidget {
  const _TagPills(this.tags);
  final List<String> tags;

  static const _height = 17.0;
  static const _hPadding = 6.0;
  static const _spacing = 4.0;
  static const _style = TextStyle(fontSize: 11, height: 1, fontWeight: FontWeight.w600);

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox(height: _height);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textScaler = MediaQuery.textScalerOf(context);

    double widthOf(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: _style),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final w = painter.width + _hPadding * 2;
      painter.dispose();
      return w;
    }

    Widget pill(String text, Color base) => Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: _hPadding),
          decoration: BoxDecoration(
            color: base.withValues(alpha: dark ? 0.2 : 0.14),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              text,
              maxLines: 1,
              style: _style.copyWith(
                color: dark ? Color.lerp(base, Colors.white, 0.5) : Color.lerp(base, Colors.black, 0.35),
              ),
            ),
          ),
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        final max = constraints.maxWidth;
        final widths = [for (final t in tags) widthOf(t)];
        var shown = 0;
        var used = 0.0;
        for (var i = 0; i < tags.length; i++) {
          final rest = tags.length - i - 1;
          final next = used + (i > 0 ? _spacing : 0) + widths[i];
          final reserve = rest > 0 ? _spacing + widthOf('+$rest') : 0;
          if (next + reserve > max) break;
          used = next;
          shown++;
        }
        final hidden = tags.length - shown;
        final grey = Theme.of(context).colorScheme.onSurfaceVariant;
        return SizedBox(
          height: _height,
          child: Row(
            children: [
              for (var i = 0; i < shown; i++) ...[
                if (i > 0) const SizedBox(width: _spacing),
                pill(tags[i], tagColor(tags[i])),
              ],
              if (hidden > 0) ...[
                if (shown > 0) const SizedBox(width: _spacing),
                // Se nemmeno un'etichetta ci sta, si mostra solo il conteggio.
                Flexible(child: pill('+$hidden', grey)),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Carta del mazzo nella vista a griglia: immagine con quantità e pallino di possesso.
class _DeckCardTile extends StatelessWidget {
  const _DeckCardTile({
    required this.entry,
    required this.italian,
    required this.hasIssues,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });
  final DeckEntry entry;
  final bool italian;
  final bool hasIssues;
  final bool selected;
  final ValueChanged<DeckEntry> onTap;
  final ValueChanged<DeckEntry> onLongPress;

  @override
  Widget build(BuildContext context) {
    final card = entry.card;
    final name = card?.displayName(italian: italian) ?? context.l10n.cardNotFound;
    return GestureDetector(
      onTap: () => onTap(entry),
      onLongPress: () => onLongPress(entry),
      child: Stack(
        children: [
          Positioned.fill(child: CardImage(scryfallUuid: card?.scryfallUuid ?? entry.row.scryfallUuid, name: name)),
          Positioned(
            left: 6,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (entry.quantity > 1) ...[
                  Text(
                    '×${entry.quantity}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12).tabular,
                  ),
                  const SizedBox(width: 5),
                ],
                OwnershipDot(color: ownershipColor(entry.ownership), size: 8),
              ]),
            ),
          ),
          if (hasIssues)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.75), shape: BoxShape.circle),
                child: const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 15),
              ),
            ),
          if (selected) ...[
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                  border: Border.all(color: Theme.of(context).colorScheme.primary, width: 3),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Positioned(
              left: 6,
              top: 6,
              child: Icon(Icons.check_circle_rounded, color: Theme.of(context).colorScheme.primary, size: 26),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tag della selezione multipla: spuntato se tutte le carte selezionate hanno il tag, trattino se
/// solo alcune. Il tocco lo aggiunge a tutte (o lo toglie, se già tutte lo hanno).
class _BulkTagSheet extends ConsumerWidget {
  const _BulkTagSheet({required this.deckId, required this.rowIds});
  final int deckId;
  final Set<int> rowIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final db = ref.read(userDatabaseProvider);
    final global = [for (final t in ref.watch(deckTagsProvider).value ?? const <DeckTag>[]) t.name];
    final rows = [
      for (final e in ref.watch(deckAnalysisProvider(deckId)).value?.entries ?? const <DeckEntry>[])
        if (rowIds.contains(e.row.id)) e.row,
    ];
    final tags = mergeTags(global, [for (final r in rows) ...r.tags]);
    int countOf(String tag) =>
        rows.where((r) => r.tags.any((t) => t.toLowerCase() == tag.toLowerCase())).length;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.tagSelectionHint,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
              ),
            ),
            for (final t in tags)
              Builder(builder: (context) {
                final n = countOf(t);
                final all = rows.isNotEmpty && n == rows.length;
                return CheckboxListTile(
                  tristate: true,
                  value: all ? true : (n == 0 ? false : null),
                  secondary: OwnershipDot(color: tagColor(t), size: 10),
                  title: Text(t),
                  onChanged: (_) {
                    HapticFeedback.selectionClick();
                    db.setTagOnDeckCards(rowIds, t, add: !all);
                  },
                );
              }),
            ListTile(
              leading: const Icon(Icons.add_rounded),
              title: Text(l10n.newTag),
              onTap: () async {
                final name = await showTextInputDialog(context, title: l10n.newTag);
                if (name == null) return;
                final tag = await db.addDeckTag(name);
                await db.setTagOnDeckCards(rowIds, tag, add: true);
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
