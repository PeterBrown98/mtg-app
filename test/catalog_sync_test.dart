import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/catalog_sync/catalog_manifest.dart';
import 'package:mtg_companion/core/catalog_sync/catalog_providers.dart';
import 'package:mtg_companion/core/catalog_sync/catalog_sync_controller.dart';
import 'package:mtg_companion/core/config/app_paths.dart';
import 'package:mtg_companion/core/providers.dart';

import 'helpers.dart';

void main() {
  late Directory root;
  late FakeCatalogSource source;
  late ProviderContainer container;

  setUp(() async {
    root = await tempDir();
    final paths = AppPaths(root);
    await paths.catalogDir.create(recursive: true);
    source = FakeCatalogSource();
    container = ProviderContainer(overrides: [
      appPathsProvider.overrideWithValue(paths),
      catalogSourceProvider.overrideWithValue(source),
    ]);
    // Mantiene vivo il provider di sync durante il test.
    container.listen(catalogSyncProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await root.delete(recursive: true);
  });

  test('senza catalogo: scarica, installa e apre', () async {
    expect(await container.read(catalogProvider.future), isNull);

    await container.read(catalogSyncProvider.notifier).sync();

    expect(container.read(catalogSyncProvider).phase, SyncPhase.updated);
    final handle = await container.read(catalogProvider.future);
    expect(handle!.info.catalogVersion, source.manifest.catalogVersion);
    expect(source.downloads, 1);
    expect(await File('${AppPaths(root).catalogFile.path}.gz.part').exists(), isFalse);
  });

  test('catalogo già aggiornato: nessun download', () async {
    await container.read(catalogSyncProvider.notifier).sync();
    await container.read(catalogSyncProvider.notifier).sync();

    expect(container.read(catalogSyncProvider).phase, SyncPhase.upToDate);
    expect(source.downloads, 1);
  });

  test('schema incompatibile: chiede di aggiornare l\'app', () async {
    final m = source.manifest;
    source.manifest = CatalogManifest(
      schemaVersion: m.schemaVersion + 1,
      catalogVersion: m.catalogVersion,
      file: m.file,
      sizeBytes: m.sizeBytes,
      sha256: m.sha256,
    );
    await container.read(catalogSyncProvider.notifier).sync();

    expect(container.read(catalogSyncProvider).phase, SyncPhase.appUpdateRequired);
    expect(source.downloads, 0);
  });

  test('download corrotto: stato failed e catalogo invariato', () async {
    source.payload = File('test/fixtures/manifest_sample.json'); // SHA-256 non corrispondente
    await container.read(catalogSyncProvider.notifier).sync();

    expect(container.read(catalogSyncProvider).phase, SyncPhase.failed);
    expect(await container.read(catalogProvider.future), isNull);
  });
}
