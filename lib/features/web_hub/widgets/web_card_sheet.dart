import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/catalog/catalog_lookup.dart';
import '../../../core/database/user/user_database.dart';
import '../../../core/database/user/user_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/scryfall/scryfall_links.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/add_to_sheet.dart';
import '../../../shared/widgets/card_image.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../../../shared/widgets/user_dialogs.dart';
import '../../deckbuilder/deck_labels.dart';

/// Aggiunta al mazzo della carta aperta nel browser (es. una pagina EDHREC): scelta della carta
/// (due per i partner), della sezione e del mazzo, con le copie già presenti in ciascun mazzo.
Future<void> showWebCardSheet(BuildContext context, {required List<CatalogCard> cards}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.8,
        child: _WebCardSheet(cards: cards, hostContext: context),
      ),
    );

class _WebCardSheet extends ConsumerStatefulWidget {
  const _WebCardSheet({required this.cards, required this.hostContext});
  final List<CatalogCard> cards;
  final BuildContext hostContext;

  @override
  ConsumerState<_WebCardSheet> createState() => _WebCardSheetState();
}

class _WebCardSheetState extends ConsumerState<_WebCardSheet> {
  int _index = 0;
  DeckBoard _board = DeckBoard.main;

  CatalogCard get _card => widget.cards[_index];

  CardRef get _ref => CardRef(
        scryfallUuid: _card.scryfallUuid,
        oracleUuid: _card.oracleUuid,
        setCode: _card.setCode,
        collectorNumber: _card.collectorNumber,
      );

  Future<void> _add(int deckId, String deckName) async {
    HapticFeedback.mediumImpact();
    await ref.read(userDatabaseProvider).addCardToDeck(deckId, _ref, board: _board);
    if (mounted) Navigator.pop(context);
    final host = widget.hostContext;
    if (host.mounted) {
      final l10n = host.l10n;
      showAddedSnackBar(host, l10n.addedTo(_board == DeckBoard.main ? deckName : '$deckName · ${l10n.boardName(_board)}'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    final decks = ref.watch(decksProvider).value ?? const <Deck>[];
    final db = ref.read(userDatabaseProvider);
    final card = _card;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 72,
                child: CardImage(scryfallUuid: card.scryfallUuid, name: '', size: ScryfallImageSize.small),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.displayName(italian: italian),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    ManaCost(card.manaCost, size: 15),
                    const SizedBox(height: 4),
                    Text(card.typeLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: muted, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      formatEuro(card.priceCents ?? card.foilPriceCents, Localizations.localeOf(context)),
                      style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700).tabular,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.previewOpen,
                icon: const Icon(Icons.open_in_new_rounded),
                onPressed: () {
                  Navigator.pop(context);
                  widget.hostContext.push(Routes.card(card.oracleId, printingId: card.printingId, base: Routes.home));
                },
              ),
            ],
          ),
        ),
        if (widget.cards.length > 1)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final (i, c) in widget.cards.indexed) ...[
                  ChoiceChip(
                    label: Text(c.displayName(italian: italian)),
                    selected: _index == i,
                    onSelected: (_) => setState(() => _index = i),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final b in const [DeckBoard.main, DeckBoard.sideboard, DeckBoard.maybeboard, DeckBoard.commander]) ...[
                ChoiceChip(
                  avatar: Icon(boardIcon(b), size: 16),
                  label: Text(l10n.boardName(b)),
                  selected: _board == b,
                  showCheckmark: false,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _board = b);
                  },
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const Divider(height: 16),
        Expanded(
          child: StreamBuilder<Map<int, int>>(
            stream: db.watchDeckCountsForOracle(card.oracleUuid),
            builder: (context, snapshot) {
              final counts = snapshot.data ?? const <int, int>{};
              return ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  for (final deck in decks)
                    ListTile(
                      leading: deck.coverScryfallUuid == null
                          ? const Icon(Icons.style_outlined)
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: SizedBox(
                                width: 44,
                                height: 32,
                                child: Image.network(
                                  scryfallImageUrl(deck.coverScryfallUuid!, size: ScryfallImageSize.artCrop),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(Icons.style_outlined),
                                ),
                              ),
                            ),
                      title: Text(deck.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(deckFormatName(context, deck.format)),
                      trailing: (counts[deck.id] ?? 0) > 0
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.positive.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.webInDeck(counts[deck.id]!),
                                style: const TextStyle(color: AppColors.positive, fontWeight: FontWeight.w600, fontSize: 12),
                              ),
                            )
                          : const Icon(Icons.add_rounded),
                      onTap: () => _add(deck.id, deck.name),
                    ),
                  ListTile(
                    leading: const Icon(Icons.add_rounded),
                    title: Text(l10n.newDeck),
                    onTap: () async {
                      final input = await showNewDeckDialog(context);
                      if (input == null) return;
                      final id = await db.createDeck(input.name, input.format);
                      await _add(id, input.name);
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
