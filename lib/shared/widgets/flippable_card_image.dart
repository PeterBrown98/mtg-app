import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/scryfall/scryfall_links.dart';
import 'card_image.dart';

/// Immagine di carta; per le bifronte si gira con un'animazione 3D (tap o pulsante).
class FlippableCardImage extends StatefulWidget {
  const FlippableCardImage({
    super.key,
    required this.scryfallUuid,
    required this.name,
    required this.hasBack,
    this.size = ScryfallImageSize.large,
  });

  final String scryfallUuid;
  final String name;
  final bool hasBack;
  final ScryfallImageSize size;

  @override
  State<FlippableCardImage> createState() => _FlippableCardImageState();
}

class _FlippableCardImageState extends State<FlippableCardImage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  late final Animation<double> _angle = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    HapticFeedback.lightImpact();
    _controller.isCompleted || _controller.velocity > 0 ? _controller.reverse() : _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.size == ScryfallImageSize.large ? ScryfallImageSize.normal : null;
    final front = CardImage(
      scryfallUuid: widget.scryfallUuid,
      name: widget.name,
      size: widget.size,
      previewSize: preview,
    );
    if (!widget.hasBack) return front;

    final back = CardImage(
      scryfallUuid: widget.scryfallUuid,
      name: widget.name,
      size: widget.size,
      previewSize: preview,
      back: true,
    );
    return GestureDetector(
      onTap: _flip,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _angle,
            builder: (context, _) {
              final angle = _angle.value * math.pi;
              final showBack = angle > math.pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: showBack
                    ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: back)
                    : front,
              );
            },
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: IconButton.filled(
              tooltip: context.l10n.flipCard,
              style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.7)),
              onPressed: _flip,
              icon: const Icon(Icons.flip_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mostra una carta ingrandita sopra la schermata corrente (tap per chiudere).
Future<void> showCardZoom(
  BuildContext context, {
  required String scryfallUuid,
  required String name,
  required bool hasBack,
}) {
  HapticFeedback.mediumImpact();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: name,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    transitionDuration: const Duration(milliseconds: 180),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.92, end: 1.0).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: child,
      ),
    ),
    pageBuilder: (context, _, _) => Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: FlippableCardImage(scryfallUuid: scryfallUuid, name: name, hasBack: hasBack),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Carta da mostrare nello zoom scorrevole.
typedef ZoomCard = ({String scryfallUuid, String name, bool hasBack});

/// Zoom su un elenco di carte: si scorre lateralmente, tap fuori dalla carta per chiudere.
Future<void> showCardZoomPager(BuildContext context, {required List<ZoomCard> cards, required int initialIndex}) {
  HapticFeedback.mediumImpact();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'zoom',
    barrierColor: Colors.black.withValues(alpha: 0.88),
    transitionDuration: const Duration(milliseconds: 180),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: child,
      ),
    ),
    pageBuilder: (context, _, _) => _ZoomPager(cards: cards, initialIndex: initialIndex),
  );
}

class _ZoomPager extends StatefulWidget {
  const _ZoomPager({required this.cards, required this.initialIndex});
  final List<ZoomCard> cards;
  final int initialIndex;

  @override
  State<_ZoomPager> createState() => _ZoomPagerState();
}

class _ZoomPagerState extends State<_ZoomPager> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex, viewportFraction: 0.86);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.cards.length,
                  onPageChanged: (i) {
                    HapticFeedback.selectionClick();
                    setState(() => _index = i);
                  },
                  itemBuilder: (context, i) {
                    final c = widget.cards[i];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          // Il tap sulla carta non chiude (gira le bifronte).
                          child: GestureDetector(
                            onTap: () {},
                            child: FlippableCardImage(scryfallUuid: c.scryfallUuid, name: c.name, hasBack: c.hasBack),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16, top: 8),
                child: Text(
                  '${_index + 1} / ${widget.cards.length}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
