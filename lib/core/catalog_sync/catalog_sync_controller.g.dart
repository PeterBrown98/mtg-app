// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_sync_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Controlla il manifest remoto e, se c'è una versione più recente, scarica e installa
/// il nuovo catalogo. Chiamato all'avvio, dall'onboarding e dalle impostazioni.

@ProviderFor(CatalogSync)
final catalogSyncProvider = CatalogSyncProvider._();

/// Controlla il manifest remoto e, se c'è una versione più recente, scarica e installa
/// il nuovo catalogo. Chiamato all'avvio, dall'onboarding e dalle impostazioni.
final class CatalogSyncProvider
    extends $NotifierProvider<CatalogSync, CatalogSyncState> {
  /// Controlla il manifest remoto e, se c'è una versione più recente, scarica e installa
  /// il nuovo catalogo. Chiamato all'avvio, dall'onboarding e dalle impostazioni.
  CatalogSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogSyncHash();

  @$internal
  @override
  CatalogSync create() => CatalogSync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CatalogSyncState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CatalogSyncState>(value),
    );
  }
}

String _$catalogSyncHash() => r'de57a8110b41000c0f194494cee8258e46b759b9';

/// Controlla il manifest remoto e, se c'è una versione più recente, scarica e installa
/// il nuovo catalogo. Chiamato all'avvio, dall'onboarding e dalle impostazioni.

abstract class _$CatalogSync extends $Notifier<CatalogSyncState> {
  CatalogSyncState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CatalogSyncState, CatalogSyncState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CatalogSyncState, CatalogSyncState>,
              CatalogSyncState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
