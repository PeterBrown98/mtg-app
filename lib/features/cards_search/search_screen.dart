import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/placeholder_view.dart';
import 'data/card_search_repository.dart';
import 'data/search_query.dart';
import 'search_labels.dart';
import 'search_providers.dart';
import 'widgets/card_preview_pager.dart';
import 'widgets/card_result_tiles.dart';
import 'widgets/filters_sheet.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _text;
  Timer? _debounce;

  /// Ultima ricerca di cui sono pronti conteggio e prima pagina: si continua a mostrarla
  /// finché la nuova non è pronta, così i risultati non "lampeggiano" a ogni tasto.
  SearchQuery? _shown;
  int _shownCount = 0;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: ref.read(searchQueryControllerProvider).text);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 60), () {
      ref.read(searchQueryControllerProvider.notifier).setText(value);
    });
    setState(() {}); // aggiorna il pulsante di cancellazione
  }

  void _clearText() {
    _text.clear();
    _onTextChanged('');
  }

  void _openCard(CardSummary card) {
    FocusScope.of(context).unfocus();
    context.push(Routes.card(card.oracleId, printingId: card.printingId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final query = ref.watch(searchQueryControllerProvider);
    final view = ref.watch(resultsViewModeProvider);

    final count = ref.watch(searchCountProvider(query));
    final firstPage = ref.watch(searchPageProvider(query, 0));
    if (count.hasValue && firstPage.hasValue) {
      _shown = query;
      _shownCount = count.requireValue;
    }
    final shown = _shown;
    final loading = shown != query;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navSearch),
        actions: [
          IconButton(
            tooltip: l10n.scanner,
            onPressed: () => context.push(Routes.scanner),
            icon: const Icon(Icons.document_scanner_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: TextField(
              controller: _text,
              onChanged: _onTextChanged,
              textInputAction: TextInputAction.search,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _text.text.isEmpty
                    ? null
                    : IconButton(icon: const Icon(Icons.close_rounded), onPressed: _clearText),
              ),
            ),
          ),
          _Toolbar(
            count: _shownCount,
            loading: loading,
            query: query,
            view: view,
          ),
          Expanded(
            child: shown == null
                ? const SizedBox.shrink()
                : _shownCount == 0
                    ? PlaceholderView(icon: Icons.search_off_rounded, message: l10n.searchNoResults)
                    : _Results(
                        key: ValueKey(view),
                        query: shown,
                        count: _shownCount,
                        view: view,
                        onTap: _openCard,
                      ),
          ),
          if (count.hasError || firstPage.hasError)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('${count.error ?? firstPage.error}', style: TextStyle(color: muted, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.count, required this.loading, required this.query, required this.view});

  final int count;
  final bool loading;
  final SearchQuery query;
  final ResultsView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final controller = ref.read(searchQueryControllerProvider.notifier);
    final filters = query.activeFilterCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: AnimatedOpacity(
              opacity: loading ? 0.5 : 1,
              duration: const Duration(milliseconds: 150),
              child: Text(
                l10n.searchResultsCount(count),
                style: theme.textTheme.bodySmall?.tabular.copyWith(color: muted),
              ),
            ),
          ),
          if (filters > 0)
            TextButton(
              onPressed: controller.clearFilters,
              child: Text(l10n.searchClearFilters),
            ),
          PopupMenuButton<SearchSort>(
            tooltip: l10n.sortTitle,
            icon: const Icon(Icons.sort_rounded),
            initialValue: query.sort,
            onSelected: controller.setSort,
            itemBuilder: (_) => [
              for (final s in SearchSort.values)
                CheckedPopupMenuItem(value: s, checked: s == query.sort, child: Text(l10n.sort(s))),
            ],
          ),
          IconButton(
            tooltip: l10n.filtersTitle,
            onPressed: () => showFiltersSheet(context),
            icon: Badge(
              isLabelVisible: filters > 0,
              label: Text('$filters'),
              child: const Icon(Icons.tune_rounded),
            ),
          ),
          IconButton(
            tooltip: view == ResultsView.grid ? l10n.viewList : l10n.viewGrid,
            onPressed: () {
              HapticFeedback.selectionClick();
              ref.read(resultsViewModeProvider.notifier).toggle();
            },
            icon: Icon(view == ResultsView.grid ? Icons.view_list_rounded : Icons.grid_view_rounded),
          ),
        ],
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({
    super.key,
    required this.query,
    required this.count,
    required this.view,
    required this.onTap,
  });

  final SearchQuery query;
  final int count;
  final ResultsView view;
  final ValueChanged<CardSummary> onTap;

  /// Carta alla posizione [index], o null se la sua pagina è ancora in caricamento.
  CardSummary? _cardAt(WidgetRef ref, int index) {
    const size = CardSearchRepository.pageSize;
    final page = ref.watch(searchPageProvider(query, index ~/ size)).value;
    final offset = index % size;
    return page != null && offset < page.length ? page[offset] : null;
  }

  void _preview(BuildContext context, int index) => showCardPreviewPager(
        context,
        query: query,
        count: count,
        initialIndex: index,
        onOpen: onTap,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeholderColor = Theme.of(context).colorScheme.surfaceContainerHigh;

    if (view == ResultsView.list) {
      return ListView.builder(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: count,
        itemExtent: 76,
        itemBuilder: (context, index) => Consumer(builder: (context, ref, _) {
          final card = _cardAt(ref, index);
          return card == null
              ? const SizedBox.shrink()
              : CardListTile(
                  card: card,
                  italian: query.italian,
                  onTap: () => onTap(card),
                  onLongPress: () => _preview(context, index),
                );
        }),
      );
    }

    return GridView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: kCardAspectRatio,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: count,
      itemBuilder: (context, index) => Consumer(builder: (context, ref, _) {
        final card = _cardAt(ref, index);
        if (card == null) {
          return DecoratedBox(
            decoration: BoxDecoration(color: placeholderColor, borderRadius: BorderRadius.circular(6)),
          );
        }
        return CardGridTile(
          card: card,
          italian: query.italian,
          onTap: () => onTap(card),
          onLongPress: () => _preview(context, index),
        );
      }),
    );
  }
}
