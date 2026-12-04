import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/user/user_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/card_image.dart';
import '../../lifetap/widgets/player_panel.dart';
import '../data/moments.dart';
import '../player_providers.dart';

Color playerColor(int index) => kPlayerColors[index % kPlayerColors.length];

/// Foto rotonda del giocatore, o l'iniziale sul suo colore.
class PlayerAvatar extends ConsumerWidget {
  const PlayerAvatar({super.key, required this.name, this.photoFile, this.colorIndex = 0, this.size = 44});

  PlayerAvatar.of(Player player, {Key? key, double size = 44})
      : this(key: key, name: player.name, photoFile: player.photoFile, colorIndex: player.colorIndex, size: size);

  final String name;
  final String? photoFile;
  final int colorIndex;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = mediaFile(ref, photoFile);
    final initial = Center(
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(color: Colors.white, fontSize: size * 0.42, fontWeight: FontWeight.w700),
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: playerColor(colorIndex)),
      clipBehavior: Clip.antiAlias,
      child: file == null
          ? initial
          : Image.file(
              file,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
              errorBuilder: (_, _, _) => initial,
            ),
    );
  }
}

/// Immagine di un file media (foto o immagine di un momento) con segnaposto.
class MediaImage extends ConsumerWidget {
  const MediaImage(this.fileName, {super.key, this.fit = BoxFit.cover, this.cacheWidth});
  final String? fileName;
  final BoxFit fit;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = mediaFile(ref, fileName);
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: const Center(child: Icon(Icons.image_not_supported_outlined)),
    );
    if (file == null) return placeholder;
    return Image.file(file, fit: fit, cacheWidth: cacheWidth, errorBuilder: (_, _, _) => placeholder);
  }
}

/// Immagine di un mazzo del giocatore: file caricato, illustrazione della carta
/// (affiancata al partner se presente) o segnaposto.
class PlayerDeckArt extends StatelessWidget {
  const PlayerDeckArt({
    super.key,
    this.scryfallUuid,
    this.partnerScryfallUuid,
    this.imageFile,
    this.width = 64,
    this.height = 46,
    this.radius = 6,
  });

  PlayerDeckArt.of(PlayerDeck deck, {Key? key, double width = 64, double height = 46, double radius = 6})
      : this(
          key: key,
          scryfallUuid: deck.scryfallUuid,
          partnerScryfallUuid: deck.partnerScryfallUuid,
          imageFile: deck.imageFile,
          width: width,
          height: height,
          radius: radius,
        );

  final String? scryfallUuid;
  final String? partnerScryfallUuid;
  final String? imageFile;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (imageFile != null) {
      child = MediaImage(imageFile, cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round());
    } else if (scryfallUuid != null && partnerScryfallUuid != null) {
      child = Row(children: [
        Expanded(child: CardArt(scryfallUuid: scryfallUuid!, width: width / 2, height: height, radius: 0)),
        Expanded(child: CardArt(scryfallUuid: partnerScryfallUuid!, width: width / 2, height: height, radius: 0)),
      ]);
    } else if (scryfallUuid != null) {
      child = CardArt(scryfallUuid: scryfallUuid!, width: width, height: height, radius: 0);
    } else {
      child = ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: Icon(Icons.style_outlined, size: height * 0.45, color: Theme.of(context).colorScheme.onSurfaceVariant),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}

/// Selettore multiplo dei momenti, divisi per categoria.
class MomentSelector extends StatelessWidget {
  const MomentSelector({super.key, required this.selected, required this.onChanged});
  final Set<Moment> selected;
  final ValueChanged<Set<Moment>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget chip(Moment m) => FilterChip(
          avatar: Icon(m.icon, size: 16),
          showCheckmark: false,
          label: Text(m.label(l10n)),
          selected: selected.contains(m),
          onSelected: (on) => onChanged(on ? {...selected, m} : ({...selected}..remove(m))),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final mood in Mood.values) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 6),
            child: Text(
              '${mood.emoji()}  ${mood.label(l10n)}',
              style: TextStyle(color: mood.color, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final m in Moment.ofMood(mood)) chip(m),
            if (mood == Mood.neutral) chip(Moment.any),
          ]),
        ],
      ],
    );
  }
}

/// Momenti salvati (chiavi) → enum, ignorando chiavi sconosciute.
Set<Moment> momentsOf(List<String> keys) => {for (final k in keys) ?Moment.parse(k)};

/// Scelta della categoria di un'immagine.
class MoodSelector extends StatelessWidget {
  const MoodSelector({super.key, required this.selected, required this.onChanged});
  final Mood selected;
  final ValueChanged<Mood> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<Mood>(
      showSelectedIcon: false,
      segments: [
        for (final mood in Mood.values)
          ButtonSegment(value: mood, label: Text('${mood.emoji()} ${mood.label(l10n)}')),
      ],
      selected: {selected},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
