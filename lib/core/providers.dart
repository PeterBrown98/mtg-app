import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_sync/catalog_source.dart';
import 'config/app_config.dart';
import 'config/app_paths.dart';
import 'database/user/user_database.dart';

part 'providers.g.dart';

/// Inizializzati in main() e iniettati con override nel ProviderScope.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) => throw UnimplementedError('override in main()');

@Riverpod(keepAlive: true)
AppPaths appPaths(Ref ref) => throw UnimplementedError('override in main()');

@Riverpod(keepAlive: true)
UserDatabase userDatabase(Ref ref) {
  final db = UserDatabase.open(ref.watch(appPathsProvider).userDbFile);
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
CatalogSource catalogSource(Ref ref) => HttpCatalogSource(
      manifestUri: AppConfig.catalogManifestUri,
      userAgent: AppConfig.userAgent,
    );
