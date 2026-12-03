import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../database/catalog/catalog_database.dart';
import '../providers.dart';
import 'catalog_installer.dart';
import 'catalog_providers.dart';
import 'reconcile.dart';

part 'catalog_sync_controller.g.dart';

enum SyncPhase { idle, checking, downloading, installing, upToDate, updated, failed, appUpdateRequired }

class CatalogSyncState {
  const CatalogSyncState(this.phase, {this.received = 0, this.total = 0, this.error});

  final SyncPhase phase;
  final int received;
  final int total;
  final Object? error;

  bool get isBusy =>
      phase == SyncPhase.checking || phase == SyncPhase.downloading || phase == SyncPhase.installing;

  double? get progress => total > 0 ? (received / total).clamp(0.0, 1.0) : null;
}

/// Controlla il manifest remoto e, se c'è una versione più recente, scarica e installa
/// il nuovo catalogo. Chiamato all'avvio, dall'onboarding e dalle impostazioni.
@Riverpod(keepAlive: true)
class CatalogSync extends _$CatalogSync {
  static const _installer = CatalogInstaller();

  @override
  CatalogSyncState build() => const CatalogSyncState(SyncPhase.idle);

  Future<void> sync({bool force = false}) async {
    if (state.isBusy) return;
    final paths = ref.read(appPathsProvider);
    final download = File('${paths.catalogFile.path}.gz.part');
    try {
      state = const CatalogSyncState(SyncPhase.checking);
      final source = ref.read(catalogSourceProvider);
      final manifest = await source.fetchManifest();

      if (manifest.schemaVersion != kCatalogSchemaVersion) {
        state = CatalogSyncState(
          SyncPhase.appUpdateRequired,
          error: IncompatibleCatalogException(manifest.schemaVersion),
        );
        return;
      }

      String? installed;
      try {
        installed = (await ref.read(catalogProvider.future))?.info.catalogVersion;
      } catch (_) {
        installed = null; // catalogo locale illeggibile: va sostituito
      }
      if (!force && !manifest.isNewerThan(installed)) {
        state = const CatalogSyncState(SyncPhase.upToDate);
        return;
      }

      state = CatalogSyncState(SyncPhase.downloading, total: manifest.sizeBytes);
      var lastPercent = -1;
      await source.download(
        manifest,
        download,
        onProgress: (received, total) {
          // Aggiorna la UI al massimo una volta per punto percentuale.
          final percent = total > 0 ? received * 100 ~/ total : 0;
          if (percent != lastPercent && ref.mounted) {
            lastPercent = percent;
            state = CatalogSyncState(SyncPhase.downloading, received: received, total: total);
          }
        },
      );

      state = const CatalogSyncState(SyncPhase.installing);
      final prepared = await _installer.prepare(
        compressed: download,
        manifest: manifest,
        target: paths.catalogFile,
      );
      await ref.read(catalogProvider.notifier).install(prepared, _installer);
      final handle = await ref.read(catalogProvider.future);
      if (handle != null) {
        try {
          await reconcileUserData(ref.read(userDatabaseProvider), handle.db);
        } catch (_) {
          // Il riallineamento è un'ottimizzazione: un errore non deve invalidare l'aggiornamento.
        }
      }
      state = const CatalogSyncState(SyncPhase.updated);
    } catch (e) {
      if (ref.mounted) state = CatalogSyncState(SyncPhase.failed, error: e);
    } finally {
      if (await download.exists()) await download.delete();
    }
  }
}
