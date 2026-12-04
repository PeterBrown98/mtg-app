import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Scrive [content] in un file temporaneo e apre il pannello di condivisione di sistema
/// (salva su Drive, invia via chat/email, ecc.).
Future<void> shareTextFile({required String fileName, required String content, required String mimeType}) async {
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, fileName));
  await file.writeAsString(content, encoding: utf8);
  await SharePlus.instance.share(ShareParams(
    files: [XFile(file.path, mimeType: mimeType)],
    subject: fileName,
  ));
}

/// Come [shareTextFile] per un file binario (es. il backup .zip).
Future<void> shareBytesFile({required String fileName, required Uint8List bytes, required String mimeType}) async {
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, fileName));
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(ShareParams(
    files: [XFile(file.path, mimeType: mimeType)],
    subject: fileName,
  ));
}

/// Fa scegliere un file all'utente e ne restituisce il contenuto (null se annullato).
Future<Uint8List?> pickBytesFile({required List<String> extensions}) async {
  final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: extensions);
  return file?.readAsBytes();
}

/// Fa scegliere un file all'utente e ne restituisce il testo (null se annullato).
Future<String?> pickTextFile({required List<String> extensions}) async {
  final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: extensions);
  if (file == null) return null;
  return utf8.decode(await file.readAsBytes(), allowMalformed: true);
}

/// Nome file con data, es. "mtg-companion-backup-2026-12-03.json".
String datedFileName(String prefix, String extension) {
  final d = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '$prefix-${d.year}-${two(d.month)}-${two(d.day)}.$extension';
}
