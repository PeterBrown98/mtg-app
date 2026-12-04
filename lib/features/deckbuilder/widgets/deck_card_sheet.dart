import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/user/user_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/scryfall/scryfall_links.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/card_image.dart';
import '../../../shared/widgets/flippable_card_image.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../../../shared/widgets/user_dialogs.dart';
import '../../cards_search/data/card_detail.dart';
import '../../cards_search/search_providers.dart';
import '../data/deck_analysis.dart';
import '../deck_labels.dart';
import '../deck_providers.dart';

/// Anteprima di una carta del mazzo: quantità, board, tag, versione.
Future<void> showDeckCardSheet(BuildContext context, {required int deckId, required int rowId}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.5,
        maxChildSize: 1,
        builder: (context, controller) => _DeckCardSheet(deckId: deckId, rowId: rowId, controller: controller),
      ),
    );

class _DeckCardSheet extends ConsumerStatefulWidget {
  const _DeckCardSheet({required this.deckId, required this.rowId, required this.controller});
  final int deckId;
  final int rowId;
  final ScrollController controller;

  @override
  ConsumerState<_DeckCardSheet> createState() => _DeckCardSheetState();
}

class _DeckCardSheetState extends ConsumerState<_DeckCardSheet> {
  /// Spostando la carta o cambiandone la versione la riga può fondersi con un'altra.
  late int _rowId = widget.rowId;
  DeckEntry? _last;

  UserDatabase get _db => ref.read(userDatabaseProvider);

  Future<void> _toggleTag(DeckCard row, String tag) async {
    HapticFeedback.selectionClick();
    final tags = row.tags.contains(tag) ? [...row.tags.where((t) => t != tag)] : [...row.tags, tag];
    await _db.setDeckCardTags(row.id, tags);
  }

  Future<void> _newTag(DeckCard row) async {
    final name = await showTextInputDialog(context, title: context.l10n.newTag);
    if (name == null) return;
    final tag = await _db.addDeckTag(name);
    await _db.setDeckCardTags(row.id, [...row.tags, tag]);
  }

  Future<void> _move(DeckCard row, DeckBoard board) async {
    HapticFeedback.selectionClick();
    final id = await _db.moveDeckCard(row.id, board);
    if (mounted) setState(() => _rowId = id);
  }

  Future<void> _changePrinting(DeckEntry entry) async {
    final card = entry.card;
    if (card == null) return;
    final picked = await showPrintingPicker(context, oracleId: card.oracleId, currentUuid: entry.row.scryfallUuid);
    if (picked == null) return;
    final id = await _db.changeDeckCardPrinting(entry.row.id, picked);
    if (mounted) setState(() => _rowId = id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    final analysis = ref.watch(deckAnalysisProvider(widget.deckId)).value;
    final deck = ref.watch(deckProvider(widget.deckId)).value;
    final collection = ref.watch(collectionCountsProvider).value ?? CollectionCounts.empty;
    final globalTags = ref.watch(deckTagsProvider).value ?? const <DeckTag>[];

    final found = analysis?.entries.where((e) => e.row.id == _rowId).firstOrNull;
    if (found == null && analysis != null && _last != null) {
      // Riga rimossa (quantità a zero o eliminata).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
    }
    final entry = found ?? _last;
    if (entry == null) return const Center(child: CircularProgressIndicator());
    _last = entry;

    final row = entry.row;
    final card = entry.card;
    final name = card?.displayName(italian: italian) ?? l10n.cardNotFound;
    final ownedTotal = collection.byOracle[row.oracleUuid] ?? 0;
    final ownedExact = collection.byPrinting[row.scryfallUuid] ?? 0;

    // Tag proposti: elenco comune + quelli già usati nel mazzo (anche se tolti dall'elenco).
    final available = mergeTags(
      [for (final t in globalTags) t.name],
      [for (final e in analysis?.entries ?? const <DeckEntry>[]) ...e.row.tags],
    );
    final boards = [
      DeckBoard.main,
      DeckBoard.sideboard,
      DeckBoard.maybeboard,
      if (deck != null && commanderDeckSize(deck.format) != null || row.board == DeckBoard.commander)
        DeckBoard.commander,
    ];

    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(color: muted, letterSpacing: 1.1, fontWeight: FontWeight.w600),
          ),
        );

    final screenWidth = MediaQuery.sizeOf(context).width;
    return ListView(
      controller: widget.controller,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (card != null)
          Center(
            child: SizedBox(
              width: (screenWidth * 0.62).clamp(160.0, 300.0),
              child: GestureDetector(
                onLongPress: () =>
                    showCardZoom(context, scryfallUuid: card.scryfallUuid, name: name, hasBack: card.hasBackImage),
                child: FlippableCardImage(
                  key: ValueKey(card.scryfallUuid),
                  scryfallUuid: card.scryfallUuid,
                  name: name,
                  hasBack: card.hasBackImage,
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Padding(padding: const EdgeInsets.only(top: 4), child: ManaCost(card?.manaCost, size: 18)),
            ],
          ),
        ),
        if (card != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Text(
              '${card.setName ?? card.setCode.toUpperCase()} · #${card.collectorNumber} · '
              '${formatEuro(card.priceFor(row.finish), locale)}',
              style: TextStyle(color: muted).tabular,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.inDeck, style: TextStyle(color: muted, fontSize: 12)),
                    const SizedBox(height: 4),
                    QuantityStepper(
                      quantity: row.quantity,
                      min: 1,
                      onChanged: (q) => _db.setDeckCardQuantity(row.id, q),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.inCollection, style: TextStyle(color: muted, fontSize: 12)),
                    const SizedBox(height: 10),
                    Row(children: [
                      OwnershipDot(color: ownershipColor(entry.ownership)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          ownedTotal == 0 ? '0' : l10n.ownedSummary(ownedTotal, ownedExact),
                          style: const TextStyle(fontWeight: FontWeight.w600).tabular,
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
        section(l10n.deckCards),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in boards)
                ChoiceChip(
                  avatar: Icon(boardIcon(b), size: 18),
                  label: Text(l10n.boardName(b)),
                  selected: row.board == b,
                  showCheckmark: false,
                  onSelected: row.board == b ? null : (_) => _move(row, b),
                ),
            ],
          ),
        ),
        section(l10n.tagsTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in mergeTags(available, row.tags))
                FilterChip(
                  label: Text(t),
                  selected: row.tags.contains(t),
                  onSelected: (_) => _toggleTag(row, t),
                ),
              ActionChip(
                avatar: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.newTag),
                onPressed: () => _newTag(row),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Divider(),
        if (card != null) ...[
          ListTile(
            leading: const Icon(Icons.collections_outlined),
            title: Text(l10n.changePrinting),
            onTap: () => _changePrinting(entry),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(l10n.openCardDetail),
            onTap: () {
              Navigator.pop(context);
              context.push(Routes.card(card.oracleId, printingId: card.printingId, base: Routes.decks));
            },
          ),
          ListTile(
            leading: const Icon(Icons.image_outlined),
            title: Text(l10n.setAsCover),
            onTap: () {
              _db.updateDeck(widget.deckId, coverScryfallUuid: row.scryfallUuid);
              Navigator.pop(context);
            },
          ),
        ],
        ListTile(
          leading: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
          title: Text(l10n.removeFromDeck, style: TextStyle(color: theme.colorScheme.error)),
          onTap: () {
            _db.setDeckCardQuantity(row.id, 0);
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}

/// Griglia delle stampe di una carta per sceglierne un'altra (es. illustrazione diversa).
Future<CardRef?> showPrintingPicker(BuildContext context, {required int oracleId, required String currentUuid}) =>
    showModalBottomSheet<CardRef>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 1,
        builder: (context, controller) =>
            _PrintingPicker(oracleId: oracleId, currentUuid: currentUuid, controller: controller),
      ),
    );

class _PrintingPicker extends ConsumerWidget {
  const _PrintingPicker({required this.oracleId, required this.currentUuid, required this.controller});
  final int oracleId;
  final String currentUuid;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final detail = ref.watch(cardDetailProvider(oracleId)).value;
    if (detail == null) return const Center(child: CircularProgressIndicator());

    CardRef refOf(PrintingWithSet p) => CardRef(
          scryfallUuid: p.printing.scryfallUuid,
          oracleUuid: detail.card.oracleUuid,
          setCode: p.printing.setCode,
          collectorNumber: p.printing.collectorNumber,
        );

    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              '${l10n.changePrinting} · ${detail.printings.length}',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 130,
              mainAxisSpacing: 12,
              crossAxisSpacing: 8,
              childAspectRatio: 0.56,
            ),
            itemCount: detail.printings.length,
            itemBuilder: (context, i) {
              final p = detail.printings[i];
              final selected = p.printing.scryfallUuid == currentUuid;
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.pop(context, selected ? null : refOf(p)),
                onLongPress: () => showCardZoom(
                  context,
                  scryfallUuid: p.printing.scryfallUuid,
                  name: detail.card.name,
                  hasBack: p.printing.hasBackImage == 1,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(7),
                        border: selected ? Border.all(color: theme.colorScheme.primary, width: 3) : null,
                      ),
                      child: CardImage(
                        scryfallUuid: p.printing.scryfallUuid,
                        name: detail.card.name,
                        size: ScryfallImageSize.normal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.printing.setCode.toUpperCase()} #${p.printing.collectorNumber}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      formatEuro(p.printing.priceEurCents ?? p.printing.priceEurFoilCents, locale),
                      style: TextStyle(fontSize: 12, color: muted).tabular,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
