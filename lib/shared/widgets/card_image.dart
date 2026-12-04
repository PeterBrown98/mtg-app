import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/scryfall/scryfall_links.dart';

/// Immagine di una carta con cache su disco, angoli arrotondati e segnaposto col nome.
class CardImage extends StatelessWidget {
  const CardImage({
    super.key,
    required this.scryfallUuid,
    required this.name,
    this.size = ScryfallImageSize.normal,
    this.back = false,
    this.previewSize,
  });

  final String scryfallUuid;
  final String name;
  final ScryfallImageSize size;
  final bool back;

  /// Se indicata, mentre si carica [size] si mostra questa versione più piccola
  /// (di solito già in cache dalla griglia) invece del segnaposto col nome.
  final ScryfallImageSize? previewSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 300.0;
        final radius = BorderRadius.circular(width * 0.047);
        final placeholder = DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: radius,
            border: Border.all(color: scheme.outline),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        );

        // Contorno sottile: separa il bordo nero delle carte dallo sfondo scuro dell'app.
        final outline = Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.black.withValues(alpha: 0.12);

        return AspectRatio(
          aspectRatio: kCardAspectRatio,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: outline, width: width < 80 ? 0.5 : 1),
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: CachedNetworkImage(
                imageUrl: scryfallImageUrl(scryfallUuid, size: size, back: back),
                // Decodifica alla dimensione mostrata: meno memoria e scroll più fluido.
                memCacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 150),
                placeholder: (_, _) => previewSize == null
                    ? placeholder
                    : CachedNetworkImage(
                        imageUrl: scryfallImageUrl(scryfallUuid, size: previewSize!, back: back),
                        fit: BoxFit.cover,
                        fadeInDuration: Duration.zero,
                        placeholder: (_, _) => placeholder,
                        errorWidget: (_, _, _) => placeholder,
                      ),
                errorWidget: (_, _, _) => placeholder,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Solo l'illustrazione della carta (art crop Scryfall), ritagliata nel riquadro indicato.
class CardArt extends StatelessWidget {
  const CardArt({super.key, required this.scryfallUuid, this.width = 64, this.height = 46, this.radius = 6});

  final String scryfallUuid;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(color: scheme.surfaceContainerHigh);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: CachedNetworkImage(
          imageUrl: scryfallImageUrl(scryfallUuid, size: ScryfallImageSize.artCrop),
          memCacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
          fit: BoxFit.cover,
          fadeInDuration: const Duration(milliseconds: 150),
          placeholder: (_, _) => placeholder,
          errorWidget: (_, _, _) => placeholder,
        ),
      ),
    );
  }
}
