import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/scryfall/scryfall_links.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/flippable_card_image.dart';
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
    final l10n = context.l10n;
    final current = _cardAt(_index);
    final locale = Localizations.localeOf(context);

    return GestureDetector(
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
            const SizedBox(height: 18),
            if (current != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  current.displayName(italian: widget.query.italian),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${formatEuro(current.displayPriceCents, locale)}  ·  ${_index + 1}/${widget.count}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13).tabular,
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  _close();
                  widget.onOpen(current);
                },
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.open_in_full_rounded, size: 18),
                label: Text(l10n.previewOpen),
              ),
            ],
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
