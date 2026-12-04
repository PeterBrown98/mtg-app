import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

/// File dei giocatori (foto, immagini, audio) nella cartella media dell'app.
/// Nel database si salva solo il nome del file.
class MediaStore {
  MediaStore(this.dir);

  final Directory dir;
  final _random = Random();

  File file(String name) => File(p.join(dir.path, name));

  /// Nuovo nome univoco, es. "img_1733312345678_4821.jpg".
  String newName(String prefix, String extension) {
    final ext = extension.startsWith('.') ? extension.substring(1) : extension;
    return '${prefix}_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(10000)}.${ext.isEmpty ? 'bin' : ext.toLowerCase()}';
  }

  /// Copia un file esterno (galleria, file scelto) nella cartella media.
  Future<String> import(String sourcePath, {required String prefix}) async {
    await dir.create(recursive: true);
    final name = newName(prefix, p.extension(sourcePath));
    await File(sourcePath).copy(file(name).path);
    return name;
  }

  /// Salva dei byte (es. un audio scelto da file) come nuovo file media.
  Future<String> writeBytes(List<int> bytes, {required String prefix, required String extension}) async {
    await dir.create(recursive: true);
    final name = newName(prefix, extension);
    await file(name).writeAsBytes(bytes, flush: true);
    return name;
  }

  Future<void> delete(Iterable<String?> names) async {
    for (final name in names) {
      if (name == null) continue;
      final f = file(name);
      if (await f.exists()) await f.delete();
    }
  }
}
