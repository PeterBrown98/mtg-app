import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/user/user_providers.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../../shared/widgets/user_dialogs.dart';
import 'deck_providers.dart';

class DecksScreen extends ConsumerWidget {
  const DecksScreen({super.key});

  Future<void> _newDeck(BuildContext context, WidgetRef ref) async {
    final input = await showNewDeckDialog(context);
    if (input == null) return;
    final id = await ref.read(userDatabaseProvider).createDeck(input.name, input.format);
    if (context.mounted) context.go(Routes.deck(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final decks = ref.watch(decksProvider).value;
    final summaries = ref.watch(deckSummariesProvider).value ?? const {};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navDecks)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newDeck(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newDeck),
      ),
      body: decks == null
          ? const SizedBox.shrink()
          : decks.isEmpty
              ? PlaceholderView(icon: Icons.style_outlined, message: l10n.decksEmptyHint)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: decks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final deck = decks[i];
                    final summary = summaries[deck.id] ?? DeckSummary.empty;
                    return _DeckCardTile(
                      name: deck.name,
                      format: deckFormatName(context, deck.format),
                      summary: summary,
                      coverUuid: deck.coverScryfallUuid ?? summary.coverUuid,
                      onTap: () => context.go(Routes.deck(deck.id)),
                    );
                  },
                ),
    );
  }
}

class _DeckCardTile extends StatelessWidget {
  const _DeckCardTile({
    required this.name,
    required this.format,
    required this.summary,
    required this.coverUuid,
    required this.onTap,
  });

  final String name;
  final String format;
  final DeckSummary summary;
  final String? coverUuid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 120,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (coverUuid != null)
                CachedNetworkImage(
                  imageUrl: scryfallImageUrl(coverUuid!, size: ScryfallImageSize.artCrop),
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.3),
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                )
              else
                ColoredBox(color: scheme.surfaceContainerHigh),
              // Sfumatura per la leggibilità del testo sopra l'arte.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Colors.black.withValues(alpha: 0.88), Colors.black.withValues(alpha: 0.25)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$format · ${l10n.cardsCount(summary.cards)} · ${formatEuro(summary.valueCents, locale)}',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13).tabular,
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
