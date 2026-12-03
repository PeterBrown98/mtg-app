/// Configurazione statica dell'app.
abstract final class AppConfig {
  /// Manifest del catalogo pubblicato dalla pipeline (release `catalog` del repository).
  static final Uri catalogManifestUri = Uri.parse(
    'https://github.com/PeterBrown98/mtg-app/releases/download/catalog/manifest.json',
  );

  static const String userAgent = 'MTGCompanion/0.1';
}
