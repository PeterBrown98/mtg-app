import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Percorsi dei file dell'app (risolti una volta all'avvio).
class AppPaths {
  AppPaths(this.root);

  final Directory root;

  Directory get catalogDir => Directory(p.join(root.path, 'catalog'));
  File get catalogFile => File(p.join(catalogDir.path, 'catalog.db'));
  File get userDbFile => File(p.join(root.path, 'user.db'));

  /// Foto e audio dei giocatori (fanno parte del backup).
  Directory get mediaDir => Directory(p.join(root.path, 'media'));

  static Future<AppPaths> resolve() async {
    final paths = AppPaths(await getApplicationSupportDirectory());
    await paths.catalogDir.create(recursive: true);
    await paths.mediaDir.create(recursive: true);
    return paths;
  }
}
