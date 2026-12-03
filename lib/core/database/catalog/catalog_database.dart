import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'catalog_database.g.dart';

/// Versione dello schema di catalog.db supportata da questa build dell'app.
/// Deve coincidere con SCHEMA_VERSION in pipeline/mtgcatalog/constants.py.
const int kCatalogSchemaVersion = 1;

class IncompatibleCatalogException implements Exception {
  IncompatibleCatalogException(this.found);
  final int? found;

  @override
  String toString() =>
      'Catalogo con schema $found, atteso $kCatalogSchemaVersion: serve aggiornare l\'app';
}

/// Riepilogo del catalogo installato.
class CatalogInfo {
  const CatalogInfo({
    required this.catalogVersion,
    required this.generatedAt,
    required this.scryfallUpdatedAt,
    required this.oracleCards,
    required this.printings,
  });

  final String catalogVersion;
  final DateTime? generatedAt;
  final DateTime? scryfallUpdatedAt;
  final int oracleCards;
  final int printings;
}

/// Catalogo carte in sola lettura, prodotto dalla pipeline e sostituito per intero
/// ad ogni aggiornamento. Drift non crea né migra tabelle (enableMigrations: false).
@DriftDatabase(include: {'catalog.drift'})
class CatalogDatabase extends _$CatalogDatabase {
  CatalogDatabase(super.executor);

  /// Apre il file in un isolate di background, in sola lettura.
  factory CatalogDatabase.open(File file) {
    return CatalogDatabase(
      NativeDatabase.createInBackground(
        file,
        enableMigrations: false,
        setup: (db) => db.execute('PRAGMA query_only = ON'),
      ),
    );
  }

  @override
  int get schemaVersion => kCatalogSchemaVersion;

  Future<Map<String, String>> metaValues() async {
    final rows = await select(meta).get();
    return {for (final r in rows) ?r.key: r.value};
  }

  /// Verifica che il file sia leggibile e con lo schema atteso.
  /// Con [integrity] esegue anche `PRAGMA quick_check` (più lento: solo all'installazione).
  /// Lancia [IncompatibleCatalogException] se lo schema non coincide.
  Future<CatalogInfo> validate({bool integrity = false}) async {
    if (integrity) {
      final check = await customSelect('PRAGMA quick_check').getSingle();
      final result = check.data.values.first;
      if (result != 'ok') {
        throw StateError('Catalogo corrotto: $result');
      }
    }
    final values = await metaValues();
    final schema = int.tryParse(values['schema_version'] ?? '');
    if (schema != kCatalogSchemaVersion) {
      throw IncompatibleCatalogException(schema);
    }
    return info(values);
  }

  Future<CatalogInfo> info([Map<String, String>? values]) async {
    values ??= await metaValues();
    final oracleCount = await (selectOnly(oracleCards)..addColumns([oracleCards.id.count()]))
        .map((r) => r.read(oracleCards.id.count())!)
        .getSingle();
    final printingCount = await (selectOnly(printings)..addColumns([printings.id.count()]))
        .map((r) => r.read(printings.id.count())!)
        .getSingle();
    return CatalogInfo(
      catalogVersion: values['catalog_version'] ?? '',
      generatedAt: DateTime.tryParse(values['generated_at'] ?? ''),
      scryfallUpdatedAt: DateTime.tryParse(values['scryfall_updated_at'] ?? ''),
      oracleCards: oracleCount,
      printings: printingCount,
    );
  }
}
