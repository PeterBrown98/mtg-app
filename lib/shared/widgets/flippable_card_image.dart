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
