import '../../../core/database/catalog/catalog_database.dart';
import '../../../core/database/catalog/catalog_lookup.dart';
import '../../../core/scryfall/scryfall_links.dart';

/// Carta riconosciuta dall'indirizzo della pagina aperta nel browser integrato.
sealed class WebCardLink {
  const WebCardLink();

  /// Riconosce le pagine di una carta: EDHREC (carta, comandante, mazzo medio, `route/?cc=`)
  /// e Scryfall (stampa precisa). Null per le altre pagine.
  static WebCardLink? parse(Uri uri) {
    final host = uri.host.toLowerCase();
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (host == 'edhrec.com' || host.endsWith('.edhrec.com')) {
      if (segments.length >= 2 && const {'cards', 'commanders', 'average-decks'}.contains(segments[0])) {
        return EdhrecSlugLink(segments[1].toLowerCase());
      }
      final cc = uri.queryParameters['cc'];
      if (segments.firstOrNull == 'route' && cc != null && cc.trim().isNotEmpty) return CardNameLink(cc.trim());
      return null;
    }
    if (host == 'scryfall.com' || host.endsWith('.scryfall.com')) {
      if (segments.length >= 3 && segments[0] == 'card') return SetNumberLink(segments[1], segments[2]);
    }
    return null;
  }

  /// Carte del catalogo corrispondenti (due per le coppie di comandanti partner).
  Future<List<CatalogCard>> resolve(CatalogDatabase db);
}

class EdhrecSlugLink extends WebCardLink {
  const EdhrecSlugLink(this.slug);
  final String slug;

  @override
  Future<List<CatalogCard>> resolve(CatalogDatabase db) => db.cardsByEdhrecSlug(slug, edhrecSlug);

  @override
  bool operator ==(Object other) => other is EdhrecSlugLink && other.slug == slug;
  @override
  int get hashCode => slug.hashCode;
}

class CardNameLink extends WebCardLink {
  const CardNameLink(this.name);
  final String name;

  @override
  Future<List<CatalogCard>> resolve(CatalogDatabase db) async => [?await db.cardByName(name)];

  @override
  bool operator ==(Object other) => other is CardNameLink && other.name == name;
  @override
  int get hashCode => name.hashCode;
}

class SetNumberLink extends WebCardLink {
  const SetNumberLink(this.setCode, this.collectorNumber);
  final String setCode;
  final String collectorNumber;

  @override
  Future<List<CatalogCard>> resolve(CatalogDatabase db) async => [?await db.cardBySetNumber(setCode, collectorNumber)];

  @override
  bool operator ==(Object other) =>
      other is SetNumberLink && other.setCode == setCode && other.collectorNumber == collectorNumber;
  @override
  int get hashCode => Object.hash(setCode, collectorNumber);
}
