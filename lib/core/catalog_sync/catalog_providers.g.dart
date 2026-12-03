// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Catalogo installato: `null` se non è ancora stato scaricato.
/// Va in errore se il file è illeggibile o con schema incompatibile.

@ProviderFor(Catalog)
final catalogProvider = CatalogProvider._();

/// Catalogo installato: `null` se non è ancora stato scaricato.
/// Va in errore se il file è illeggibile o con schema incompatibile.
final class CatalogProvider
    extends $AsyncNotifierProvider<Catalog, CatalogHandle?> {
  /// Catalogo installato: `null` se non è ancora stato scaricato.
  /// Va in errore se il file è illeggibile o con schema incompatibile.
  CatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogHash();

  @$internal
  @override
  Catalog create() => Catalog();
}

String _$catalogHash() => r'563bcb88d5275b9c7e62fa87446a9b5a63bff161';

/// Catalogo installato: `null` se non è ancora stato scaricato.
/// Va in errore se il file è illeggibile o con schema incompatibile.

abstract class _$Catalog extends $AsyncNotifier<CatalogHandle?> {
  FutureOr<CatalogHandle?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<CatalogHandle?>, CatalogHandle?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<CatalogHandle?>, CatalogHandle?>,
              AsyncValue<CatalogHandle?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
