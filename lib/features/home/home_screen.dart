import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/database/user/user_database.dart';
import '../../core/database/user/user_providers.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/card_image.dart';
import '../../shared/widgets/user_dialogs.dart';
import '../collection/collection_providers.dart';
import '../deckbuilder/deck_providers.dart';
import '../lifetap/game_controller.dart';
import '../lifetap/game_setup.dart';
import '../lifetap/widgets/player_panel.dart';
import '../market_trends/data/trends_repository.dart';
import '../market_trends/trend_providers.dart';

/// Rialzi e ribassi del giorno per la Home (i primi 3 per parte).
final _homeMoversProvider = FutureProvider.autoDispose<(List<TrendRow>, List<TrendRow>)>((ref) async {
  final handle = await ref.watch(catalogProvider.future);
  if (handle == null) return (const <TrendRow>[], const <TrendRow>[]);
  final range = ref.watch(trendQueryProvider);
  final q = TrendQuery(
    interval: TrendInterval.day,
    minPriceCents: range.minPriceCents,
    maxPriceCents: range.maxPriceCents,
  );
  final (up, down) = await (
    handle.db.priceMovers(q, limit: 3),
    handle.db.priceMovers(q.copyWith(direction: TrendDirection.losers), limit: 3),
  ).wait;
  return (up, down);
});

/// Home: partita (riprendi o nuova con un tocco), azioni rapide, mazzi recenti,
/// collezione e mercato del giorno.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    Widget section(String title, {VoidCallback? onMore}) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 8, 10),
          child: Row(children: [
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            if (onMore != null)
              TextButton(onPressed: onMore, child: Text(l10n.seeAll)),
          ]),
        );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 4),
              child: Row(children: [
                const CustomPaint(size: Size.square(52), painter: AppLogoPainter(scale: 0.95)),
                const SizedBox(width: 8),
                Text(
                  l10n.appTitle,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: scheme.onSurface),
                ),
              ]),
            ),
            const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 0), child: _GameCard()),
            const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: _QuickActions()),
            section(l10n.yourDecks, onMore: () => context.go(Routes.decks)),
            const _RecentDecks(),
            section(l10n.navCollection, onMore: () => context.go(Routes.collection)),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: _CollectionCard()),
            const _Market(),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Partita

class _GameCard extends ConsumerWidget {
  const _GameCard();

  Future<void> _quickStart(BuildContext context, WidgetRef ref, GameSetup setup) async {
    HapticFeedback.mediumImpact();
    final l10n = context.l10n;
    await launchGame(ref, setup, defaultName: (i) => l10n.playerN(i + 1));
    if (context.mounted) context.push(Routes.game);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final game = ref.watch(gameProvider);
    final last = ref.watch(lastGameSetupProvider);

    final Widget body;
    if (game != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.gameInProgress, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text(
            [
              l10n.playersCount(game.players.length),
              if (game.turnTracking && game.turn > 0) l10n.turnN(game.turn),
            ].join(' · '),
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final p in game.players)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: kPlayerColors[p.colorIndex % kPlayerColors.length],
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text(
                  '${p.name} · ${p.life}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13).tabular,
                ),
              ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              onPressed: () => context.push(Routes.game),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.resumeGame),
            ),
            const SizedBox(width: 8),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => context.go(Routes.lifetap),
              child: Text(l10n.newGame),
            ),
          ]),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.navLifetap, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text(
            last == null ? l10n.homeGameHint : l10n.homeGameLast(last.players, last.life),
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Row(children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              onPressed: last == null ? () => context.go(Routes.lifetap) : () => _quickStart(context, ref, last),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.newGame),
            ),
            const SizedBox(width: 8),
            if (last != null)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => context.go(Routes.lifetap),
                child: Text(l10n.homeGameSetup),
              ),
          ]),
        ],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, Color.lerp(scheme.primary, Colors.black, 0.55)!],
        ),
        boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Stack(children: [
        Positioned(
          right: -18,
          top: -18,
          child: Icon(Icons.favorite_rounded, size: 120, color: Colors.white.withValues(alpha: 0.08)),
        ),
        Padding(padding: const EdgeInsets.all(18), child: body),
      ]),
    );
  }
}

// ------------------------------------------------------------------ Azioni rapide

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: Material(
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.outline),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(children: [
                  Icon(icon, color: scheme.primary, size: 26),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ]),
              ),
            ),
          ),
        );
    return Row(children: [
      action(Icons.document_scanner_outlined, l10n.homeScanner, () => context.push(Routes.scanner)),
      const SizedBox(width: 10),
      action(Icons.groups_rounded, l10n.players, () => context.go(Routes.players)),
      const SizedBox(width: 10),
      action(Icons.trending_up_rounded, l10n.homeTrends, () => context.go(Routes.trends)),
      const SizedBox(width: 10),
      action(Icons.public_rounded, l10n.moreWebHub, () => context.go(Routes.webHub)),
      const SizedBox(width: 10),
      action(Icons.quiz_outlined, l10n.homeGuess, () => context.go(Routes.guess)),
    ]);
  }
}

// ------------------------------------------------------------------ Mazzi

class _RecentDecks extends ConsumerWidget {
  const _RecentDecks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final decks = ref.watch(decksProvider).value;
    final summaries = ref.watch(deckSummariesProvider).value ?? const {};
    if (decks == null) return const SizedBox(height: 120);
    if (decks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: OutlinedButton.icon(
          onPressed: () => context.go(Routes.decks),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.newDeck),
        ),
      );
    }
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: decks.length.clamp(0, 10),
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final deck = decks[i];
          final summary = summaries[deck.id] ?? DeckSummary.empty;
          final cover = deck.coverScryfallUuid ?? summary.coverUuid;
          return GestureDetector(
            onTap: () => context.go(Routes.deck(deck.id)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 176,
                child: Stack(fit: StackFit.expand, children: [
                  if (cover != null)
                    CardArt(scryfallUuid: cover, width: 176, height: 132, radius: 0)
                  else
                    ColoredBox(color: scheme.surfaceContainerHigh),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xDD000000)],
                        stops: [0.35, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 8,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        deck.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        deckFormatName(context, deck.format),
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ------------------------------------------------------------------ Collezione

class _CollectionCard extends ConsumerWidget {
  const _CollectionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final lists = ref.watch(userListsProvider).value ?? const <UserList>[];
    final summaries = ref.watch(listSummariesProvider).value ?? const {};
    final collection = lists.where((l) => l.kind == ListKind.collection).firstOrNull;
    final summary = collection == null ? ListSummary.empty : summaries[collection.id] ?? ListSummary.empty;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.go(collection == null ? Routes.collection : Routes.list(collection.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.collectionValue, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                const SizedBox(height: 2),
                Text(
                  formatEuro(summary.valueCents, locale),
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800).tabular,
                ),
              ]),
            ),
            Text(
              l10n.cardsAndUnique(summary.cards, summary.unique),
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13).tabular,
            ),
          ]),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Mercato

class _Market extends ConsumerWidget {
  const _Market();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final movers = ref.watch(_homeMoversProvider).value;
    if (movers == null || (movers.$1.isEmpty && movers.$2.isEmpty)) return const SizedBox.shrink();
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 8, 6),
          child: Row(children: [
            Expanded(child: Text(l10n.homeMarket, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
            TextButton(onPressed: () => context.go(Routes.trends), child: Text(l10n.seeAll)),
          ]),
        ),
        for (final row in [...movers.$1, ...movers.$2]) _MoverTile(row: row, italian: italian),
      ],
    );
  }
}

class _MoverTile extends StatelessWidget {
  const _MoverTile({required this.row, required this.italian});
  final TrendRow row;
  final bool italian;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final up = row.deltaCents > 0;
    final color = up ? AppColors.positive : AppColors.negative;
    final percent = row.deltaPercent.abs().toStringAsFixed(1).replaceAll('.', locale.languageCode == 'it' ? ',' : '.');
    return InkWell(
      onTap: () => context.push(Routes.card(row.oracleId, printingId: row.printingId, base: Routes.home)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Row(children: [
          Icon(up ? Icons.north_east_rounded : Icons.south_east_rounded, color: color, size: 18),
          const SizedBox(width: 10),
          SizedBox(width: 34, child: CardImage(scryfallUuid: row.scryfallUuid, name: '', size: ScryfallImageSize.small)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                row.displayName(italian: italian),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '${row.setCode.toUpperCase()} · ${formatEuro(row.currentCents, locale)}',
                style: TextStyle(color: muted, fontSize: 12).tabular,
              ),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${up ? '+' : '−'}${formatEuro(row.deltaCents.abs(), locale)}',
                style: TextStyle(color: color, fontWeight: FontWeight.w700).tabular),
            Text('${up ? '+' : '−'}$percent%', style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 12).tabular),
          ]),
        ]),
      ),
    );
  }
}
