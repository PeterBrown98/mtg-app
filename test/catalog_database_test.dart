import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';

import 'helpers.dart';

void main() {
  late CatalogDatabase db;

  setUp(() => db = CatalogDatabase.open(sampleCatalogDb));
  tearDown(() => db.close());

  test('valida e riassume il catalogo', () async {
    final info = await db.validate(integrity: true);
    expect(info.catalogVersion, sampleManifest().catalogVersion);
    expect(info.oracleCards, 9);
    expect(info.printings, 19);
    expect(info.scryfallUpdatedAt, isNotNull);
  });

  test('ricerca trigram per sottostringa e in italiano', () async {
    Future<List<String>> names(String query) => db
        .customSelect(
          'SELECT o.name FROM names_fts f JOIN oracle_cards o ON o.id = f.rowid WHERE names_fts MATCH ?',
          variables: [Variable.withString(query)],
        )
        .map((r) => r.read<String>('name'))
        .get();

    expect(await names('"bolt"'), ['Lightning Bolt']);
    expect(await names('"anello sol"'), ['Sol Ring']);
    expect(await names('"aberrante"'), ['Delver of Secrets // Insectile Aberration']);
  });

  test('il catalogo è in sola lettura', () async {
    expect(
      () => db.customStatement("DELETE FROM meta WHERE key = 'catalog_version'"),
      throwsA(anything),
    );
  });
}
