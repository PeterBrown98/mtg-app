import 'dart:convert';
import 'dart:io';

import 'package:mtg_companion/core/catalog_sync/catalog_manifest.dart';
import 'package:mtg_companion/core/catalog_sync/catalog_source.dart';

/// Fixture generate dalla pipeline a partire da pipeline/tests/fixtures/sample_cards.json.
final sampleCatalogDb = File('test/fixtures/catalog_sample.db');
final sampleCatalogGz = File('test/fixtures/catalog_sample.db.gz');
final sampleManifestFile = File('test/fixtures/manifest_sample.json');

CatalogManifest sampleManifest() =>
    CatalogManifest.fromJson(jsonDecode(sampleManifestFile.readAsStringSync()) as Map<String, dynamic>);

/// Sorgente finta che "scarica" copiando la fixture locale.
class FakeCatalogSource implements CatalogSource {
  FakeCatalogSource({CatalogManifest? manifest, File? payload})
      : manifest = manifest ?? sampleManifest(),
        payload = payload ?? sampleCatalogGz;

  CatalogManifest manifest;
  File payload;
  int downloads = 0;

  @override
  Future<CatalogManifest> fetchManifest() async => manifest;

  @override
  Future<void> download(CatalogManifest manifest, File dest, {ProgressCallback? onProgress}) async {
    downloads++;
    await payload.copy(dest.path);
    final size = await dest.length();
    onProgress?.call(size, size);
  }
}

Future<Directory> tempDir() => Directory.systemTemp.createTemp('mtg_test_');
