/// Contenuto di manifest.json pubblicato dalla pipeline.
class CatalogManifest {
  const CatalogManifest({
    required this.schemaVersion,
    required this.catalogVersion,
    required this.file,
    required this.sizeBytes,
    required this.sha256,
    this.generatedAt,
  });

  factory CatalogManifest.fromJson(Map<String, dynamic> json) => CatalogManifest(
        schemaVersion: json['schema_version'] as int,
        catalogVersion: json['catalog_version'] as String,
        file: json['file'] as String,
        sizeBytes: json['size_bytes'] as int,
        sha256: json['sha256'] as String,
        generatedAt: DateTime.tryParse(json['generated_at'] as String? ?? ''),
      );

  final int schemaVersion;

  /// Versione ordinabile come stringa (formato YYYYMMDDHHMMSS).
  final String catalogVersion;
  final String file;
  final int sizeBytes;
  final String sha256;
  final DateTime? generatedAt;

  /// true se questo manifest è più recente della versione installata.
  bool isNewerThan(String? installedVersion) =>
      installedVersion == null || catalogVersion.compareTo(installedVersion) > 0;
}
