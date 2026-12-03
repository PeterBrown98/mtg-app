import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/scryfall/scryfall_links.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/flippable_card_image.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../data/card_search_repository.dart';
import '../data/search_query.dart';
import '../search_providers.dart';

/// Anteprima ingrandita dei risultati (pressione prolungata sulla griglia):
/// si scorre lateralmente tra le carte, tap fuori o trascinamento verso il basso per chiudere.
Future<void> showCardPreviewPager(
  BuildContext context, {
  required SearchQuery query,
  required int count,
  required int initialIndex,
  required ValueChanged<CardSummary> onOpen,
}) {
  HapticFeedback.mediumImpact();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'preview',
    barrierColor: Colors.black.withValues(alpha: 0.88),
    transitionDuration: const Duration(milliseconds: 180),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: child,
      ),
    ),
    pageBuilder: (context, _, _) => _PreviewPager(
      query: query,
      count: count,
      initialIndex: initialIndex,
      onOpen: onOpen,
    ),
  );
}

class _PreviewPager extends ConsumerStatefulWidget {
  const _PreviewPager({required this.query, required this.count, required this.initialIndex, required this.onOpen});

  final SearchQuery query;
  final int count;
  final int initialIndex;
  final ValueChanged<CardSummary> onOpen;

  @override
  ConsumerState<_PreviewPager> createState() => _PreviewPagerState();
}

class _PreviewPagerState extends ConsumerState<_PreviewPager> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex, viewportFraction: 0.84);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  CardSummary? _cardAt(int index) {
    const size = CardSearchRepository.pageSize;
    final page = ref.watch(searchPageProvider(widget.query, index ~/ size)).value;
    final offset = index % size;
    return page != null && offset < page.length ? page[offset] : null;
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final current = _cardAt(_index);

    // Material trasparente: fornisce tema e stile del testo (senza, Flutter usa lo stile di
    // emergenza giallo sottolineato).
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _close,
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > 300) _close();
        },
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.62,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.count,
                  onPageChanged: (i) {
                    HapticFeedback.selectionClick();
                    setState(() => _index = i);
                  },
                  itemBuilder: (context, index) {
                    final card = _cardAt(index);
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: AspectRatio(
                          aspectRatio: kCardAspectRatio,
                          child: card == null
                              ? const SizedBox.shrink()
                              : GestureDetector(
                                  onTap: () {}, // il tap sulla carta non chiude l'anteprima
                                  child: FlippableCardImage(
                                    key: ValueKey(card.scryfallUuid),
                                    scryfallUuid: card.scryfallUuid,
                                    name: card.displayName(italian: widget.query.italian),
                                    hasBack: card.hasBackImage,
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 92,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: current == null
                      ? const SizedBox.shrink()
                      : _InfoPanel(
                          key: ValueKey(current.scryfallUuid),
                          card: current,
                          italian: widget.query.italian,
                          onOpen: () {
                            _close();
                            widget.onOpen(current);
                          },
                        ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pannello sotto la carta: nome e costo, tipo, prezzi e apertura della scheda.
class _InfoPanel extends StatelessWidget {
  const _InfoPanel({super.key, required this.card, required this.italian, required this.onOpen});

  final CardSummary card;
  final bool italian;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final price = card.priceCents;
    final foil = card.foilPriceCents;

    return GestureDetector(
      onTap: () {}, // i tap sul pannello non chiudono l'anteprima
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outline),
        ),
        child: Row(
          children: [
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
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ManaCost(card.manaCost, size: 15),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    card.typeLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatEuro(price ?? foil, locale),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700).tabular,
                ),
                if (price != null && foil != null)
                  Text(
                    '${context.l10n.priceFoil} ${formatEuro(foil, locale)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant).tabular,
                  ),
              ],
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: context.l10n.previewOpen,
              onPressed: onOpen,
              icon: Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
