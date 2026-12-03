import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/catalog_sync/catalog_installer.dart';
import 'package:mtg_companion/core/catalog_sync/catalog_manifest.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';

void main() {
  const installer = CatalogInstaller();
  late Directory dir;
  late File target;
  late File compressed;

  setUp(() async {
    dir = await tempDir();
    target = File(p.join(dir.path, 'catalog.db'));
    compressed = await sampleCatalogGz.copy(p.join(dir.path, 'catalog.db.gz'));
  });
  tearDown(() => dir.delete(recursive: true));

  test('prepara e attiva un catalogo valido, sostituendo quello esistente', () async {
    await target.writeAsString('vecchio catalogo');
    final prepared = await installer.prepare(
      compressed: compressed,
      manifest: sampleManifest(),
      target: target,
    );
    await installer.activate(prepared, target);

    expect(await prepared.exists(), isFalse);
    final db = CatalogDatabase.open(target);
    addTearDown(db.close);
    expect((await db.validate()).catalogVersion, sampleManifest().catalogVersion);
  });

  test('rifiuta un file con SHA-256 errato', () async {
    final m = sampleManifest();
    final wrong = CatalogManifest(
      schemaVersion: m.schemaVersion,
      catalogVersion: m.catalogVersion,
      file: m.file,
      sizeBytes: m.sizeBytes,
      sha256: '0' * 64,
    );
    await expectLater(
      installer.prepare(compressed: compressed, manifest: wrong, target: target),
      throwsA(isA<CatalogVerificationException>()),
    );
    expect(await File('${target.path}.new').exists(), isFalse);
  });

  test('rifiuta un catalogo con versione diversa dal manifest', () async {
    final m = sampleManifest();
    final mismatched = CatalogManifest(
      schemaVersion: m.schemaVersion,
      catalogVersion: '29991231000000',
      file: m.file,
      sizeBytes: m.sizeBytes,
      sha256: m.sha256,
    );
    await expectLater(
      installer.prepare(compressed: compressed, manifest: mismatched, target: target),
      throwsA(isA<CatalogVerificationException>()),
    );
    expect(await File('${target.path}.new').exists(), isFalse);
  });

  test('confronto versioni del manifest', () {
    final m = sampleManifest();
    expect(m.isNewerThan(null), isTrue);
    expect(m.isNewerThan(m.catalogVersion), isFalse);
    expect(m.isNewerThan('20000101000000'), isTrue);
    expect(m.isNewerThan('29991231000000'), isFalse);
  });
}
