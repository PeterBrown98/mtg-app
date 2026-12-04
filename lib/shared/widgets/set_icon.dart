import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Colore del simbolo di espansione in base alla rarità (come sulle carte).
Color rarityColor(String? rarity, Brightness brightness) => switch (rarity) {
      'uncommon' => const Color(0xFFA9C1CF),
      'rare' => const Color(0xFFD9B44A),
      'mythic' => const Color(0xFFEE6A2C),
      'special' || 'bonus' => const Color(0xFFB07CD8),
      _ => brightness == Brightness.dark ? const Color(0xFFE6E7EC) : const Color(0xFF15171D),
    };

/// Le icone dei set cambiano di rado: cache su disco a lunga scadenza.
final _cache = CacheManager(Config('setIcons', stalePeriod: const Duration(days: 120), maxNrOfCacheObjects: 2000));
final _loaded = <String, Future<String?>>{};

Future<String?> _load(String url) => _loaded[url] ??= () async {
      try {
        final File file = await _cache.getSingleFile(url);
        return await file.readAsString();
      } catch (_) {
        _loaded.remove(url);
        return null;
      }
    }();

/// Simbolo dell'espansione (SVG Scryfall) colorato per rarità.
class SetIcon extends StatelessWidget {
  const SetIcon({super.key, required this.uri, this.rarity, this.size = 16});

  final String? uri;
  final String? rarity;
  final double size;

  @override
  Widget build(BuildContext context) {
    final box = SizedBox.square(dimension: size);
    if (uri == null) return box;
    final color = rarityColor(rarity, Theme.of(context).brightness);
    return FutureBuilder<String?>(
      future: _load(uri!),
      builder: (context, snapshot) {
        final svg = snapshot.data;
        if (svg == null) return box;
        return SvgPicture.string(
          svg,
          width: size,
          height: size,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        );
      },
    );
  }
}
