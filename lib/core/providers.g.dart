// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Inizializzati in main() e iniettati con override nel ProviderScope.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Inizializzati in main() e iniettati con override nel ProviderScope.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// Inizializzati in main() e iniettati con override nel ProviderScope.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'5c1b3dddb072825af1ef36ad2e4723832a757276';

@ProviderFor(appPaths)
final appPathsProvider = AppPathsProvider._();

final class AppPathsProvider
    extends $FunctionalProvider<AppPaths, AppPaths, AppPaths>
    with $Provider<AppPaths> {
  AppPathsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appPathsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appPathsHash();

  @$internal
  @override
  $ProviderElement<AppPaths> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppPaths create(Ref ref) {
    return appPaths(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppPaths value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppPaths>(value),
    );
  }
}

String _$appPathsHash() => r'b863fdf542ab78dec0d3d1c5f00438c8c2d0d499';

@ProviderFor(userDatabase)
final userDatabaseProvider = UserDatabaseProvider._();

final class UserDatabaseProvider
    extends $FunctionalProvider<UserDatabase, UserDatabase, UserDatabase>
    with $Provider<UserDatabase> {
  UserDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userDatabaseHash();

  @$internal
  @override
  $ProviderElement<UserDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UserDatabase create(Ref ref) {
    return userDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserDatabase>(value),
    );
  }
}

String _$userDatabaseHash() => r'5fac26a235a913a6e8cbeb50774e1e3f8ccfe630';

@ProviderFor(catalogSource)
final catalogSourceProvider = CatalogSourceProvider._();

final class CatalogSourceProvider
    extends $FunctionalProvider<CatalogSource, CatalogSource, CatalogSource>
    with $Provider<CatalogSource> {
  CatalogSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogSourceHash();

  @$internal
  @override
  $ProviderElement<CatalogSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CatalogSource create(Ref ref) {
    return catalogSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CatalogSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CatalogSource>(value),
    );
  }
}

String _$catalogSourceHash() => r'1eae514dc4a17c83247efd2b5cca8665edd58c5e';
