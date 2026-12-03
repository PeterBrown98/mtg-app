import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

import '../database/catalog/catalog_database.dart';
import 'catalog_manifest.dart';

class CatalogVerificationException implements Exception {
  CatalogVerificationException(this.message);
  final String message;

  @override
  String toString() => 'Verifica catalogo fallita: $message';
}

/// Verifica, decomprime e attiva un catalogo scaricato.
class CatalogInstaller {
  const CatalogInstaller();

  /// Verifica SHA-256 di [compressed], lo decomprime accanto a [target] e controlla che
  /// il database sia integro e coerente con [manifest]. Ritorna il file pronto da attivare.
  Future<File> prepare({
    required File compressed,
    required CatalogManifest manifest,
    required File target,
  }) async {
    final prepared = File('${target.path}.new');
    // Hash e decompressione in un isolate separato: niente lavoro pesante sul thread UI.
    final (source, dest, sha) = (compressed.path, prepared.path, manifest.sha256);
    final error = await Isolate.run(() => _verifyAndDecompress(source, dest, sha));
    if (error != null) {
      throw CatalogVerificationException(error);
    }

    final db = CatalogDatabase.open(prepared);
    try {
      final info = await db.validate(integrity: true);
      if (info.catalogVersion != manifest.catalogVersion) {
        throw CatalogVerificationException(
            'versione ${info.catalogVersion} diversa dal manifest ${manifest.catalogVersion}');
      }
    } catch (_) {
      await db.close();
      await _deleteIfExists(prepared);
      rethrow;
    }
    await db.close();
    return prepared;
  }

  /// Sostituisce [target] con [prepared]. Il catalogo attuale deve essere già chiuso.
  Future<void> activate(File prepared, File target) async {
    for (final suffix in const ['-journal', '-wal', '-shm']) {
      await _deleteIfExists(File('${target.path}$suffix'));
    }
    if (Platform.isWindows) {
      // Su Windows rename non sovrascrive un file esistente.
      await _deleteIfExists(target);
    }
    await prepared.rename(target.path);
  }

  static Future<String?> _verifyAndDecompress(String source, String dest, String expectedSha) async {
    final digest = await sha256.bind(File(source).openRead()).first;
    if (digest.toString() != expectedSha.toLowerCase()) {
      return 'SHA-256 non corrispondente (atteso $expectedSha, ottenuto $digest)';
    }
    final out = File(dest);
    if (await out.exists()) await out.delete();
    try {
      await File(source).openRead().transform(gzip.decoder).pipe(out.openWrite());
    } on FormatException catch (e) {
      return 'decompressione fallita: $e';
    }
    return null;
  }

  static Future<void> _deleteIfExists(File file) async {
    if (await file.exists()) await file.delete();
  }
}
