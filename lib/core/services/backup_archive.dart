import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../database/user/user_database.dart';
import 'backup.dart';

const _jsonName = 'backup.json';
const _mediaPrefix = 'media/';

/// Backup completo in .zip: `backup.json` più le foto e gli audio dei giocatori.
Future<Uint8List> buildBackupArchive(UserDatabase db, Directory mediaDir) async {
  final json = await db.exportBackup();
  final archive = Archive()..addFile(ArchiveFile.bytes(_jsonName, utf8.encode(const JsonEncoder.withIndent(' ').convert(json))));
  for (final name in backupMediaFiles(json)) {
    final file = File(p.join(mediaDir.path, name));
    if (await file.exists()) archive.addFile(ArchiveFile.bytes('$_mediaPrefix$name', await file.readAsBytes()));
  }
  return ZipEncoder().encodeBytes(archive);
}

/// Ripristina un backup .zip (v3) o .json (versioni precedenti), sostituendo tutti i dati
/// utente e i file media.
Future<({int lists, int decks})> restoreBackupBytes(UserDatabase db, Directory mediaDir, Uint8List bytes) async {
  final isZip = bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;
  final Map<String, Object?> json;
  final media = <String, Uint8List>{};
  if (isZip) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final jsonFile = archive.files.where((f) => f.isFile && f.name == _jsonName).firstOrNull;
    if (jsonFile == null) throw BackupFormatException('backup.json mancante');
    json = jsonDecode(utf8.decode(jsonFile.content)) as Map<String, Object?>;
    for (final f in archive.files.where((f) => f.isFile && f.name.startsWith(_mediaPrefix))) {
      // Solo il nome del file: niente percorsi che escono dalla cartella.
      final name = p.basename(f.name);
      if (name.isNotEmpty && !name.startsWith('.')) media[name] = f.content;
    }
  } else {
    json = jsonDecode(utf8.decode(bytes, allowMalformed: true)) as Map<String, Object?>;
  }

  final result = await db.restoreBackup(json);
  await mediaDir.create(recursive: true);
  for (final MapEntry(key: name, value: data) in media.entries) {
    await File(p.join(mediaDir.path, name)).writeAsBytes(data, flush: true);
  }
  // I file non più citati dai dati ripristinati vengono rimossi.
  final keep = backupMediaFiles(json);
  await for (final entity in mediaDir.list()) {
    if (entity is File && !keep.contains(p.basename(entity.path))) await entity.delete();
  }
  return result;
}
