import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';

/// Rimuove commenti, suffissi Drift "AS Classe" e differenze di spaziatura.
List<String> normalizedStatements(String sql) {
  final noComments = sql.split('\n').map((l) => l.replaceFirst(RegExp(r'--.*$'), '')).join(' ');
  return noComments
      .split(';')
      .map((s) => s.replaceAllMapped(
            RegExp(r'\)\s*(WITHOUT ROWID)?\s*AS \w+\s*$'),
            (m) => ') ${m[1] ?? ''}',
          ))
      .map((s) => s
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAllMapped(RegExp(r'\s*([(),])\s*'), (m) => m[1]!)
          .trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

void main() {
  test('catalog.drift è allineato a pipeline/schema.sql', () {
    final pipeline = normalizedStatements(File('pipeline/schema.sql').readAsStringSync());
    final drift = normalizedStatements(File('lib/core/database/catalog/catalog.drift').readAsStringSync());
    expect(drift, pipeline);
  });

  test('versione schema allineata alla pipeline', () {
    final constants = File('pipeline/mtgcatalog/constants.py').readAsStringSync();
    final match = RegExp(r'^SCHEMA_VERSION = (\d+)', multiLine: true).firstMatch(constants)!;
    expect(int.parse(match.group(1)!), kCatalogSchemaVersion);
  });
}
