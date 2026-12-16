import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/card_image.dart';
import '../../shared/widgets/flippable_card_image.dart';
import '../../shared/widgets/placeholder_view.dart';
import 'data/trends_repository.dart';

final _trendQueryProvider = NotifierProvider<_TrendQueryController, TrendQuery>(_TrendQueryController.new);

class _TrendQueryController extends Notifier<TrendQuery> {
  @override
  TrendQuery build() => const TrendQuery();
  void set(TrendQuery q) => state = q;
}

final _moversProvider = FutureProvider.autoDispose.family<List<TrendRow>, TrendQuery>((ref, q) async {
  final handle = await ref.watch(catalogProvider.future);
  return handle == null ? const [] : handle.db.priceMovers(q);
});

final _hasTrendDataProvider = FutureProvider.autoDispose<bool>((ref) async {
  final handle = await ref.watch(catalogProvider.future);
  return handle != null && await handle.db.hasTrendData();
});

/// Primo giorno dello storico prezzi (meta `history_since` scritto dalla pipeline).
final _historySinceProvider = FutureProvider.autoDispose<DateTime?>((ref) async {
  final handle = await ref.watch(catalogProvider.future);
  if (handle == null) return null;
  return DateTime.tryParse((await handle.db.metaValues())['history_since'] ?? '');
});

/// Market movers: maggiori rialzi e ribassi di prezzo Cardmarket.
class TrendsScreen extends ConsumerWidget {
  const TrendsScreen({super.key});

  static const _minPrices = [50, 100, 200, 500, 1000];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final q = ref.watch(_trendQueryProvider);
    final set = ref.read(_trendQueryProvider.notifier).set;
    final hasData = ref.watch(_hasTrendDataProvider).value;
    final since = ref.watch(_historySinceProvider).value;
    final sinceText = since == null ? null : DateFormat.MMMd(locale.toString()).format(since);
    final historyDays = since == null ? null : DateTime.now().difference(since).inDays + 1;
    final rows = ref.watch(_moversProvider(q)).value;
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreTrends)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<TrendDirection>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: TrendDirection.winners,
                  icon: const Icon(Icons.trending_up_rounded),
                  label: Text(l10n.trendWinners),
                ),
                ButtonSegment(
                  value: TrendDirection.losers,
                  icon: const Icon(Icons.trending_down_rounded),
                  label: Text(l10n.trendLosers),
                ),
              ],
              selected: {q.direction},
              onSelectionChanged: (s) => set(q.copyWith(direction: s.first)),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final i in TrendInterval.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(switch (i) {
                        TrendInterval.day => l10n.trend24h,
                        TrendInterval.week => l10n.trend7d,
                        TrendInterval.month => l10n.trend30d,
                      }),
                      selected: q.interval == i,
                      onSelected: (_) => set(q.copyWith(interval: i)),
                    ),
                  ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: Text(q.metric == TrendMetric.percent ? '%' : '€'),
                  selected: true,
                  onSelected: (_) => set(q.copyWith(
                    metric: q.metric == TrendMetric.percent ? TrendMetric.absolute : TrendMetric.percent,
                  )),
                ),
                const SizedBox(width: 6),
                PopupMenuButton<int>(
                  onSelected: (v) => set(q.copyWith(minPriceCents: v)),
                  itemBuilder: (_) => [
                    for (final v in _minPrices)
                      CheckedPopupMenuItem(value: v, checked: v == q.minPriceCents, child: Text('≥ ${formatEuro(v, locale)}')),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.filter_alt_outlined, size: 18),
                    label: Text('≥ ${formatEuro(q.minPriceCents, locale)}'),
                  ),
                ),
              ],
            ),
          ),
          if (hasData == true && sinceText != null && historyDays != null && historyDays < 30)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.trendShortHistory(sinceText),
                      style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Expanded(
            child: hasData == false
                ? PlaceholderView(
                    icon: Icons.hourglass_bottom_rounded,
                    message: sinceText == null ? l10n.trendNoData : l10n.trendNoDataSince(sinceText),
                  )
                : rows == null
                    ? const Center(child: CircularProgressIndicator())
                    : rows.isEmpty
                        ? PlaceholderView(icon: Icons.show_chart_rounded, message: l10n.trendEmpty)
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: rows.length,
                            itemBuilder: (context, i) => _TrendTile(row: rows[i], rank: i + 1, italian: italian, byPercent: q.metric == TrendMetric.percent),
                          ),
          ),
        ],
      ),
    );
  }
}

class _TrendTile extends StatelessWidget {
  const _TrendTile({required this.row, required this.rank, required this.italian, required this.byPercent});
  final TrendRow row;
  final int rank;
  final bool italian;

  /// In evidenza la grandezza usata per l'ordinamento (€ di default), sotto l'altra.
  final bool byPercent;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final up = row.deltaCents > 0;
    final color = up ? AppColors.positive : AppColors.negative;
    final sign = up ? '+' : '−';
    final percent = row.deltaPercent.abs().toStringAsFixed(1).replaceAll('.', locale.languageCode == 'it' ? ',' : '.');
    final name = row.displayName(italian: italian);

    return InkWell(
      onTap: () => context.push(Routes.card(row.oracleId, printingId: row.printingId, base: Routes.home)),
      onLongPress: () => showCardZoom(context, scryfallUuid: row.scryfallUuid, name: name, hasBack: false),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text('$rank', style: TextStyle(color: muted, fontSize: 12).tabular),
            ),
            SizedBox(width: 40, child: CardImage(scryfallUuid: row.scryfallUuid, name: '', size: ScryfallImageSize.small)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    '${row.setCode.toUpperCase()} · ${formatEuro(row.pastCents, locale)} → ${formatEuro(row.currentCents, locale)}',
                    style: TextStyle(color: muted, fontSize: 12).tabular,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(byPercent ? '$sign$percent%' : '$sign${formatEuro(row.deltaCents.abs(), locale)}',
                    style: TextStyle(color: color, fontWeight: FontWeight.w700).tabular),
                Text(
                  byPercent ? '$sign${formatEuro(row.deltaCents.abs(), locale)}' : '$sign$percent%',
                  style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 12).tabular,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
