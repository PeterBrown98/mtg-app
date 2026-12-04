import 'package:drift/drift.dart';

import '../database/user/user_database.dart';

/// v2: tag multipli per carta (prima una sola "category") ed elenco dei tag.
const int kBackupVersion = 2;

class BackupFormatException implements Exception {
  BackupFormatException(this.message);
  final String message;

  @override
  String toString() => 'Backup non valido: $message';
}

/// Backup completo dei dati utente (liste, collezione, mazzi) in JSON.
extension UserBackup on UserDatabase {
  Future<Map<String, Object?>> exportBackup() async {
    final allLists = await select(lists).get();
    final allItems = await select(listItems).get();
    final allDecks = await select(decks).get();
    final allCards = await select(deckCards).get();
    final allTags = await (select(deckTags)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();

    Map<String, Object?> ref(dynamic r) => {
          'scryfall_uuid': r.scryfallUuid,
          'oracle_uuid': r.oracleUuid,
          'set_code': r.setCode,
          'collector_number': r.collectorNumber,
          'quantity': r.quantity,
          'finish': (r.finish as CardFinish).name,
        };

    return {
      'app': 'mtg_companion',
      'backup_version': kBackupVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'lists': [
        for (final l in allLists)
          {
            'name': l.name,
            'kind': l.kind.name,
            'sort_order': l.sortOrder,
            'created_at': l.createdAt.toUtc().toIso8601String(),
            'items': [
              for (final i in allItems.where((i) => i.listId == l.id))
                {
                  ...ref(i),
                  'condition': i.condition.name,
                  'language': i.language,
                  'added_at': i.addedAt.toUtc().toIso8601String(),
                },
            ],
          },
      ],
      'deck_tags': [for (final t in allTags) t.name],
      'decks': [
        for (final d in allDecks)
          {
            'name': d.name,
            'format': d.format,
            'description': d.description,
            'cover_scryfall_uuid': d.coverScryfallUuid,
            'created_at': d.createdAt.toUtc().toIso8601String(),
            'updated_at': d.updatedAt.toUtc().toIso8601String(),
            'cards': [
              for (final c in allCards.where((c) => c.deckId == d.id))
                {...ref(c), 'board': c.board.name, 'tags': c.tags},
            ],
          },
      ],
    };
  }

  /// Sostituisce tutti i dati utente con il contenuto del backup.
  Future<({int lists, int decks})> restoreBackup(Map<String, Object?> json) async {
    if (json['app'] != 'mtg_companion' || json['backup_version'] is! int) {
      throw BackupFormatException('file non riconosciuto');
    }
    if ((json['backup_version'] as int) > kBackupVersion) {
      throw BackupFormatException('creato da una versione più recente dell\'app');
    }
    T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;
    DateTime date(Object? v) => DateTime.tryParse(v as String? ?? '') ?? DateTime.now();

    final backupLists = (json['lists'] as List? ?? const []).cast<Map<String, Object?>>();
    final backupDecks = (json['decks'] as List? ?? const []).cast<Map<String, Object?>>();

    await transaction(() async {
      await delete(deckCards).go();
      final backupTags = json['deck_tags'];
      if (backupTags is List) {
        await delete(deckTags).go();
        for (final (i, name) in backupTags.map((t) => t.toString()).indexed) {
          await into(deckTags).insert(DeckTagsCompanion.insert(name: name, sortOrder: Value(i)),
              mode: InsertMode.insertOrIgnore);
        }
      }
      await delete(decks).go();
      await delete(listItems).go();
      await delete(lists).go();

      for (final l in backupLists) {
        final listId = await into(lists).insert(ListsCompanion.insert(
          name: l['name'] as String,
          kind: enumByName(ListKind.values, l['kind'], ListKind.custom),
          sortOrder: Value(l['sort_order'] as int? ?? 0),
          createdAt: Value(date(l['created_at'])),
        ));
        for (final i in (l['items'] as List? ?? const []).cast<Map<String, Object?>>()) {
          await into(listItems).insert(
            ListItemsCompanion.insert(
              listId: listId,
              scryfallUuid: i['scryfall_uuid'] as String,
              oracleUuid: i['oracle_uuid'] as String,
              setCode: i['set_code'] as String,
              collectorNumber: i['collector_number'] as String,
              quantity: Value(i['quantity'] as int? ?? 1),
              finish: Value(enumByName(CardFinish.values, i['finish'], CardFinish.nonfoil)),
              condition: Value(enumByName(CardCondition.values, i['condition'], CardCondition.nm)),
              language: Value(i['language'] as String? ?? 'en'),
              addedAt: Value(date(i['added_at'])),
            ),
            mode: InsertMode.insertOrIgnore,
          );
        }
      }
      // Le liste di sistema devono sempre esistere.
      for (final kind in [ListKind.collection, ListKind.wishlist, ListKind.trade]) {
        final exists = await (select(lists)..where((x) => x.kind.equalsValue(kind))).get();
        if (exists.isEmpty) {
          await into(lists).insert(ListsCompanion.insert(name: kind.name, kind: kind, sortOrder: Value(kind.index)));
        }
      }

      for (final d in backupDecks) {
        final deckId = await into(decks).insert(DecksCompanion.insert(
          name: d['name'] as String,
          format: d['format'] as String,
          description: Value(d['description'] as String?),
          coverScryfallUuid: Value(d['cover_scryfall_uuid'] as String?),
          createdAt: Value(date(d['created_at'])),
          updatedAt: Value(date(d['updated_at'])),
        ));
        for (final c in (d['cards'] as List? ?? const []).cast<Map<String, Object?>>()) {
          await into(deckCards).insert(
            DeckCardsCompanion.insert(
              deckId: deckId,
              scryfallUuid: c['scryfall_uuid'] as String,
              oracleUuid: c['oracle_uuid'] as String,
              setCode: c['set_code'] as String,
              collectorNumber: c['collector_number'] as String,
              quantity: Value(c['quantity'] as int? ?? 1),
              finish: Value(enumByName(CardFinish.values, c['finish'], CardFinish.nonfoil)),
              board: Value(enumByName(DeckBoard.values, c['board'], DeckBoard.main)),
              // I backup v1 avevano una sola "category".
              tags: Value(mergeTags(const [], [
                ...?(c['tags'] as List?)?.map((t) => t.toString()),
                if (c['category'] is String) c['category'] as String,
              ])),
            ),
            mode: InsertMode.insertOrIgnore,
          );
        }
      }
    });
    return (lists: backupLists.length, decks: backupDecks.length);
  }
}
