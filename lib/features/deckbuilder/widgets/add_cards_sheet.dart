import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/catalog_sync/catalog_providers.dart';
import '../../../core/database/catalog/catalog_lookup.dart';
import '../../../core/database/user/deck_formats.dart';
import '../../../core/database/user/user_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/scryfall/scryfall_links.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/card_image.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../../../shared/widgets/placeholder_view.dart';
import '../../cards_search/data/card_search_repository.dart';
import '../../cards_search/data/search_query.dart';
import '../../cards_search/search_providers.dart';
import '../../cards_search/widgets/card_preview_pager.dart';
import '../data/deck_analysis.dart';
import '../deck_labels.dart';
import '../deck_providers.dart';

/// Ricerca rapida per aggiungere carte al mazzo senza lasciare la schermata.
Future<void> showAddCardsSheet(BuildContext context, {required Deck deck}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(heightFactor: 0.94, child: _AddCardsSheet(deck: deck)),
    );

/// Copie già presenti nel mazzo, per sezione e per carta logica (oracle_uuid).
typedef _BoardCounts = Map<DeckBoard, Map<String, int>>;

class _AddCardsSheet extends ConsumerStatefulWidget {
  const _AddCardsSheet({required this.deck});
  final Deck deck;

  @override
  ConsumerState<_AddCardsSheet> createState() => _AddCardsSheetState();
}

class _AddCardsSheetState extends ConsumerState<_AddCardsSheet> {
  final _search = TextEditingController();
  String _text = '';
  Timer? _debounce;
  bool _identityOnly = true;
  bool _legalOnly = true;
  DeckBoard _board = DeckBoard.main;

  bool get _isCommanderFormat => kCommanderFormats.contains(widget.deck.format);

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _setText(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 80), () => setState(() => _text = v));
  }

  Future<void> _add(CardSummary summary, {DeckBoard? board, int quantity = 1}) async {
    HapticFeedback.lightImpact();
    final handle = await ref.read(catalogProvider.future);
    final card = (await handle?.db.cardsByUuid([summary.scryfallUuid]))?[summary.scryfallUuid];
    if (card == null) return;
    await ref.read(userDatabaseProvider).addCardToDeck(
          widget.deck.id,
          CardRef(
            scryfallUuid: card.scryfallUuid,
            oracleUuid: card.oracleUuid,
            setCode: card.setCode,
            collectorNumber: card.collectorNumber,
          ),
          board: board ?? _board,
          quantity: quantity,
        );
  }

  /// Toglie una copia dalla sezione scelta: prima dalla stessa stampa, altrimenti dall'ultima riga.
  Future<void> _remove(CardSummary summary, List<DeckCard> rows) async {
    final candidates = rows.where((r) => r.board == _board && r.oracleUuid == summary.oracleUuid).toList();
    if (candidates.isEmpty) return;
    HapticFeedback.selectionClick();
    final row = candidates.where((r) => r.scryfallUuid == summary.scryfallUuid).firstOrNull ?? candidates.last;
    await ref.read(userDatabaseProvider).setDeckCardQuantity(row.id, row.quantity - 1);
  }

  void _preview(SearchQuery query, int count, int index) {
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    showCardPreviewPager(
      context,
      query: query,
      count: count,
      initialIndex: index,
      onOpen: (card) {
        navigator.pop();
        router.push(Routes.card(card.oracleId, printingId: card.printingId, base: Routes.decks));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    final rows = ref.watch(deckCardsProvider(widget.deck.id)).value ?? const <DeckCard>[];
    final analysis = ref.watch(deckAnalysisProvider(widget.deck.id)).value;
    final owned = ref.watch(collectionCountsProvider).value ?? CollectionCounts.empty;

    // Identità del comandante (per i formati con comandante).
    final commanderIdentity = analysis?.entries
        .where((e) => e.row.board == DeckBoard.commander)
        .fold<int?>(null, (mask, e) => (mask ?? 0) | (e.card?.colorIdentity ?? 0));
    final useIdentity = _isCommanderFormat && _identityOnly && commanderIdentity != null;

    final format = widget.deck.format == kCasualFormat ? null : widget.deck.format;
    final query = SearchQuery(
      text: _text,
      italian: italian,
      format: _legalOnly ? format : null,
      identity: useIdentity ? commanderIdentity : null,
    );
    final count = ref.watch(searchCountProvider(query)).value;

    final counts = <DeckBoard, Map<String, int>>{for (final b in DeckBoard.values) b: {}};
    final boardTotals = <DeckBoard, int>{};
    for (final r in rows) {
      final m = counts[r.board]!;
      m[r.oracleUuid] = (m[r.oracleUuid] ?? 0) + r.quantity;
      boardTotals[r.board] = (boardTotals[r.board] ?? 0) + r.quantity;
    }

    final boards = [
      DeckBoard.main,
      DeckBoard.sideboard,
      DeckBoard.maybeboard,
      if (_isCommanderFormat) DeckBoard.commander,
    ];

    return Column(
      children: [
        _Header(deck: widget.deck, analysis: analysis),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: TextField(
            controller: _search,
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _search.clear();
                        _setText('');
                      },
                    ),
            ),
            onChanged: _setText,
          ),
        ),
        // Sezione in cui aggiungere + filtri rapidi.
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final b in boards) ...[
                ChoiceChip(
                  avatar: Icon(boardIcon(b), size: 16),
                  label: Text('${l10n.boardName(b)} · ${boardTotals[b] ?? 0}'),
                  selected: _board == b,
                  showCheckmark: false,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _board = b);
                  },
                ),
                const SizedBox(width: 6),
              ],
              if (format != null || (_isCommanderFormat && commanderIdentity != null))
                VerticalDivider(width: 14, indent: 10, endIndent: 10, color: scheme.outline),
              if (_isCommanderFormat && commanderIdentity != null) ...[
                FilterChip(
                  avatar: _identityOnly ? null : const Icon(Icons.palette_outlined, size: 16),
                  label: Text(l10n.addFilterIdentity),
                  selected: _identityOnly,
                  onSelected: (v) => setState(() => _identityOnly = v),
                ),
                const SizedBox(width: 6),
              ],
              if (format != null)
                FilterChip(
                  avatar: _legalOnly ? null : const Icon(Icons.gavel_rounded, size: 16),
                  label: Text(l10n.addFilterLegal(deckFormatLabel(format, casualLabel: ''))),
                  selected: _legalOnly,
                  onSelected: (v) => setState(() => _legalOnly = v),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
          child: Row(
            children: [
              Text(
                count == null ? '' : l10n.cardsCount(count),
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12).tabular,
              ),
              const Spacer(),
              Text(
                l10n.addingTo(l10n.boardName(_board)),
                style: TextStyle(color: scheme.primary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: count == 0
              ? PlaceholderView(icon: Icons.search_off_rounded, message: l10n.searchNoResults)
              : ListView.builder(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  itemCount: count ?? 0,
                  itemExtent: 104,
                  itemBuilder: (context, index) => Consumer(builder: (context, ref, _) {
                    const size = CardSearchRepository.pageSize;
                    final page = ref.watch(searchPageProvider(query, index ~/ size)).value;
                    final offset = index % size;
                    if (page == null || offset >= page.length) return const SizedBox.shrink();
                    final card = page[offset];
                    final legendary = card.typeLine.contains('Legendary') &&
                        (card.typeLine.contains('Creature') || card.typeLine.contains('Planeswalker'));
                    return _ResultRow(
                      card: card,
                      italian: italian,
                      board: _board,
                      counts: counts,
                      owned: owned.byOracle[card.oracleUuid] ?? 0,
                      canBeCommander: _isCommanderFormat && legendary && _board != DeckBoard.commander,
                      multiAdd: !_isCommanderFormat,
                      onTap: () => _preview(query, count ?? 0, index),
                      onAdd: (n) => _add(card, quantity: n),
                      onRemove: () => _remove(card, rows),
                      onCommander: () => _add(card, board: DeckBoard.commander),
                    );
                  }),
                ),
        ),
      ],
    );
  }
}

/// Intestazione: nome del mazzo, carte giocabili rispetto a quelle richieste e valore.
class _Header extends StatelessWidget {
  const _Header({required this.deck, required this.analysis});
  final Deck deck;
  final DeckAnalysis? analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final expected = commanderDeckSize(deck.format) ?? (deck.format == kCasualFormat ? null : 60);
    final playable = analysis?.playableCount ?? 0;
    final complete = expected != null && playable == expected;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.addCards, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                Text(
                  deck.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _Stat(
            value: expected == null ? '$playable' : '$playable/$expected',
            label: l10n.boardMain,
            color: complete ? AppColors.positive : null,
          ),
          const SizedBox(width: 16),
          _Stat(value: formatEuro(analysis?.valueCents ?? 0, locale), label: l10n.sortValue),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.color});
  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color).tabular),
        Text(label, style: TextStyle(fontSize: 11, color: muted)),
      ],
    );
  }
}

/// Riga di un risultato: immagine, nome e costo, tipo, prezzo, possesso e copie già nel mazzo,
/// con il selettore della quantità ben visibile a destra.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.card,
    required this.italian,
    required this.board,
    required this.counts,
    required this.owned,
    required this.canBeCommander,
    required this.multiAdd,
    required this.onTap,
    required this.onAdd,
    required this.onRemove,
    required this.onCommander,
  });

  final CardSummary card;
  final bool italian;
  final DeckBoard board;
  final _BoardCounts counts;
  final int owned;
  final bool canBeCommander;

  /// Pressione prolungata su + aggiunge 4 copie (non nei formati singleton).
  final bool multiAdd;
  final VoidCallback onTap;
  final ValueChanged<int> onAdd;
  final VoidCallback onRemove;
  final VoidCallback onCommander;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final inBoard = counts[board]![card.oracleUuid] ?? 0;
    final elsewhere = [
      for (final b in DeckBoard.values)
        if (b != board && (counts[b]![card.oracleUuid] ?? 0) > 0) (b, counts[b]![card.oracleUuid]!),
    ];
    final price = card.displayPriceCents;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 10, 6),
        color: inBoard > 0 ? scheme.primary.withValues(alpha: 0.06) : null,
        child: Row(
          children: [
            SizedBox(
              width: 66,
              child: CardImage(scryfallUuid: card.scryfallUuid, name: '', size: ScryfallImageSize.small),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          card.displayName(italian: italian),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ManaCost(card.manaCost, size: 14),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    card.displayType(italian: italian),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Pill(
                        text: price == null ? '—' : formatEuro(price, locale),
                        color: scheme.primary,
                        strong: true,
                      ),
                      if (owned > 0)
                        _Pill(
                          icon: Icons.inventory_2_outlined,
                          text: '$owned',
                          color: AppColors.positive,
                          tooltip: l10n.inCollection,
                        ),
                      for (final (b, n) in elsewhere)
                        _Pill(icon: boardIcon(b), text: '$n', color: muted, tooltip: l10n.boardName(b)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            if (canBeCommander)
              IconButton(
                tooltip: l10n.setAsCommander,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.workspace_premium_outlined, color: scheme.secondary),
                onPressed: onCommander,
              ),
            _QuantityStepper(
              count: inBoard,
              onAdd: () => onAdd(1),
              onAddMany: multiAdd ? () => onAdd(4) : null,
              onRemove: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color, this.icon, this.strong = false, this.tooltip});
  final String text;
  final Color color;
  final IconData? icon;
  final bool strong;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: strong ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 3)],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: strong ? 13 : 12,
              fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
            ).tabular,
          ),
        ],
      ),
    );
    return tooltip == null ? pill : Tooltip(message: tooltip!, child: pill);
  }
}

/// Selettore della quantità: "+" pieno quando la carta non c'è, altrimenti − N +
/// con il numero di copie in grande.
class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.count, required this.onAdd, required this.onRemove, this.onAddMany});
  final int count;
  final VoidCallback onAdd;
  final VoidCallback? onAddMany;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    Widget button(IconData icon, VoidCallback onPressed, {VoidCallback? onLongPress, required bool filled, String? tooltip}) =>
        Tooltip(
          message: tooltip ?? '',
          child: Material(
            color: filled ? scheme.primary : Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              onLongPress: onLongPress == null
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      onLongPress();
                    },
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(icon, size: 24, color: filled ? scheme.onPrimary : scheme.primary),
              ),
            ),
          ),
        );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SizeTransition(sizeFactor: animation, axis: Axis.horizontal, alignment: AlignmentDirectional.centerEnd, child: child),
      ),
      child: count == 0
          ? Padding(
              key: const ValueKey('add'),
              padding: const EdgeInsets.all(4),
              child: button(Icons.add_rounded, onAdd, onLongPress: onAddMany, filled: true, tooltip: l10n.addCards),
            )
          : Container(
              key: const ValueKey('stepper'),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: scheme.primary.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  button(count == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded, onRemove, filled: false),
                  SizedBox(
                    width: 30,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 140),
                      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                      child: Text(
                        '$count',
                        key: ValueKey(count),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: scheme.primary).tabular,
                      ),
                    ),
                  ),
                  button(Icons.add_rounded, onAdd, onLongPress: onAddMany, filled: true),
                ],
              ),
            ),
    );
  }
}
