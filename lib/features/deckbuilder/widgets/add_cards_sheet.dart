import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/catalog_sync/catalog_providers.dart';
import '../../../core/database/catalog/catalog_lookup.dart';
import '../../../core/database/user/deck_formats.dart';
import '../../../core/database/user/user_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/scryfall/scryfall_links.dart';
import '../../../core/settings/settings.dart';
import '../../../shared/widgets/card_image.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../../cards_search/data/card_search_repository.dart';
import '../../cards_search/data/search_query.dart';
import '../../cards_search/search_providers.dart';
import '../deck_providers.dart';

/// Ricerca rapida per aggiungere carte al mazzo senza lasciare la schermata.
Future<void> showAddCardsSheet(BuildContext context, {required Deck deck}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(heightFactor: 0.92, child: _AddCardsSheet(deck: deck)),
    );

class _AddCardsSheet extends ConsumerStatefulWidget {
  const _AddCardsSheet({required this.deck});
  final Deck deck;

  @override
  ConsumerState<_AddCardsSheet> createState() => _AddCardsSheetState();
}

class _AddCardsSheetState extends ConsumerState<_AddCardsSheet> {
  String _text = '';
  Timer? _debounce;
  bool _identityOnly = true;

  bool get _isCommanderFormat => kCommanderFormats.contains(widget.deck.format);

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _add(CardSummary summary, {DeckBoard board = DeckBoard.main}) async {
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
          board: board,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    final rows = ref.watch(deckCardsProvider(widget.deck.id)).value ?? const <DeckCard>[];
    final analysis = ref.watch(deckAnalysisProvider(widget.deck.id)).value;

    // Identità del comandante (per i formati con comandante).
    final commanderIdentity = analysis?.entries
        .where((e) => e.row.board == DeckBoard.commander)
        .fold<int?>(null, (mask, e) => (mask ?? 0) | (e.card?.colorIdentity ?? 0));
    final useIdentity = _isCommanderFormat && _identityOnly && commanderIdentity != null;

    final format = widget.deck.format == kCasualFormat ? null : widget.deck.format;
    final query = SearchQuery(
      text: _text,
      italian: italian,
      format: format,
      identity: useIdentity ? commanderIdentity : null,
    );
    final page = ref.watch(searchPageProvider(query, 0)).value ?? const <CardSummary>[];
    final inDeck = <int, int>{};
    for (final r in rows.where((r) => r.board != DeckBoard.maybeboard)) {
      final printing = analysis?.entries.where((e) => e.row.id == r.id).firstOrNull?.card;
      if (printing != null) inDeck[printing.oracleId] = (inDeck[printing.oracleId] ?? 0) + r.quantity;
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            autofocus: true,
            decoration: InputDecoration(hintText: l10n.searchHint, prefixIcon: const Icon(Icons.search_rounded)),
            onChanged: (v) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 80), () => setState(() => _text = v));
            },
          ),
        ),
        if (_isCommanderFormat && commanderIdentity != null)
          SwitchListTile(
            dense: true,
            title: Text(l10n.onlyCommanderIdentity),
            value: _identityOnly,
            onChanged: (v) => setState(() => _identityOnly = v),
          ),
        if (format != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.onlyLegalIn(deckFormatLabel(format, casualLabel: '')),
                  style: TextStyle(color: muted, fontSize: 12)),
            ),
          ),
        Expanded(
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: page.length,
            itemBuilder: (context, i) {
              final card = page[i];
              final count = inDeck[card.oracleId] ?? 0;
              final legendary = card.typeLine.contains('Legendary') &&
                  (card.typeLine.contains('Creature') || card.typeLine.contains('Planeswalker'));
              return ListTile(
                leading: SizedBox(
                  width: 40,
                  child: CardImage(scryfallUuid: card.scryfallUuid, name: '', size: ScryfallImageSize.small),
                ),
                title: Text(card.displayName(italian: italian), maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Row(children: [ManaCost(card.manaCost, size: 13)]),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (count > 0)
                      Text('×$count', style: TextStyle(color: muted, fontWeight: FontWeight.w600)),
                    if (_isCommanderFormat && legendary)
                      IconButton(
                        tooltip: l10n.setAsCommander,
                        icon: const Icon(Icons.workspace_premium_outlined),
                        onPressed: () => _add(card, board: DeckBoard.commander),
                      ),
                    IconButton.filledTonal(
                      tooltip: l10n.addCards,
                      icon: const Icon(Icons.add_rounded),
                      onPressed: () => _add(card),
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
