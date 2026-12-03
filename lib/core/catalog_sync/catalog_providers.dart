import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../database/catalog/catalog_database.dart';
import '../providers.dart';
import 'catalog_installer.dart';

part 'catalog_providers.g.dart';

/// Catalogo aperto e relativo riepilogo.
class CatalogHandle {
  const CatalogHandle(this.db, this.info);
  final CatalogDatabase db;
  final CatalogInfo info;
}

/// Catalogo installato: `null` se non è ancora stato scaricato.
/// Va in errore se il file è illeggibile o con schema incompatibile.
@Riverpod(keepAlive: true)
class Catalog extends _$Catalog {
  CatalogDatabase? _db;

  @override
  Future<CatalogHandle?> build() async {
    ref.onDispose(_closeCurrent);
    final file = ref.watch(appPathsProvider).catalogFile;
    if (!await file.exists()) return null;

    final db = CatalogDatabase.open(file);
    try {
      final info = await db.validate();
      _db = db;
      return CatalogHandle(db, info);
    } catch (_) {
      await db.close();
      rethrow;
    }
  }

  /// Sostituisce il catalogo corrente con [prepared] (già verificato) e lo riapre.
  Future<void> install(File prepared, CatalogInstaller installer) async {
    await _closeCurrent();
    await installer.activate(prepared, ref.read(appPathsProvider).catalogFile);
    ref.invalidateSelf();
    await future;
  }

  Future<void> _closeCurrent() async {
    final db = _db;
    _db = null;
    await db?.close();
  }
}
