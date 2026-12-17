import 'package:drift/drift.dart';

import '../database/user/user_database.dart';

/// v2: tag multipli per carta (prima una sola "category") ed elenco dei tag.
/// v3: profili dei giocatori (mazzi, immagini, frasi); i file stanno nello zip.
/// v4: categoria delle immagini e giocatore bersaglio delle frasi.
/// v5: cartelle dei mazzi.
const int kBackupVersion = 5;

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
    final allFolders = await select(deckFolders).get();
    final allDecks = await select(decks).get();
    final allCards = await select(deckCards).get();
    final allTags = await (select(deckTags)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
    final allPlayers = await select(players).get();
    final allPlayerDecks = await select(playerDecks).get();
    final allMedia = await select(playerMediaItems).get();
    String? iso(DateTime? d) => d?.toUtc().toIso8601String();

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
      'deck_folders': [
        for (final f in allFolders) {'id': f.id, 'name': f.name, 'parent_id': f.parentId},
      ],
      'decks': [
        for (final d in allDecks)
          {
            'id': d.id,
            'name': d.name,
            'format': d.format,
            'description': d.description,
            'cover_scryfall_uuid': d.coverScryfallUuid,
            'folder_id': d.folderId,
            'created_at': d.createdAt.toUtc().toIso8601String(),
            'updated_at': d.updatedAt.toUtc().toIso8601String(),
            'cards': [
              for (final c in allCards.where((c) => c.deckId == d.id))
                {...ref(c), 'board': c.board.name, 'tags': c.tags},
            ],
          },
      ],
      'players': [
        for (final p in allPlayers)
          {
            'id': p.id,
            'name': p.name,
            'photo_file': p.photoFile,
            'color_index': p.colorIndex,
            'tts_pitch': p.ttsPitch,
            'tts_rate': p.ttsRate,
            'tts_voice': p.ttsVoice,
            'created_at': iso(p.createdAt),
            'decks': [
              for (final d in allPlayerDecks.where((d) => d.playerId == p.id))
                {
                  'name': d.name,
                  'scryfall_uuid': d.scryfallUuid,
                  'partner_scryfall_uuid': d.partnerScryfallUuid,
                  'image_file': d.imageFile,
                  'deck_id': d.deckId,
                  'last_used_at': iso(d.lastUsedAt),
                  'use_count': d.useCount,
                },
            ],
            'media': [
              for (final m in allMedia.where((m) => m.playerId == p.id))
                {
                  'id': m.id,
                  'kind': m.kind.name,
                  'text': m.body,
                  'file': m.file,
                  'moments': m.moments,
                  'mood': m.mood?.name,
                  'target_player_id': m.targetPlayerId,
                  'created_at': iso(m.createdAt),
                },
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
    final backupPlayers = (json['players'] as List? ?? const []).cast<Map<String, Object?>>();

    await transaction(() async {
      await delete(playerMediaItems).go();
      await delete(playerDecks).go();
      await delete(players).go();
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
      await delete(deckFolders).go();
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

      // Cartelle: prima tutte, poi i collegamenti alla cartella madre (nuovi id).
      final folderIds = <int, int>{};
      final backupFolders = (json['deck_folders'] as List? ?? const []).cast<Map<String, Object?>>();
      for (final f in backupFolders) {
        final id = await into(deckFolders).insert(DeckFoldersCompanion.insert(name: f['name'] as String));
        if (f['id'] is int) folderIds[f['id'] as int] = id;
      }
      for (final f in backupFolders) {
        final id = folderIds[f['id']];
        final parent = folderIds[f['parent_id']];
        if (id == null || parent == null) continue;
        await (update(deckFolders)..where((x) => x.id.equals(id))).write(DeckFoldersCompanion(parentId: Value(parent)));
      }

      final deckIds = <int, int>{};
      for (final d in backupDecks) {
        final deckId = await into(decks).insert(DecksCompanion.insert(
          name: d['name'] as String,
          format: d['format'] as String,
          description: Value(d['description'] as String?),
          coverScryfallUuid: Value(d['cover_scryfall_uuid'] as String?),
          folderId: Value(folderIds[d['folder_id']]),
          createdAt: Value(date(d['created_at'])),
          updatedAt: Value(date(d['updated_at'])),
        ));
        if (d['id'] is int) deckIds[d['id'] as int] = deckId;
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

      final playerIds = <int, int>{};
      final targets = <int, int>{}; // frase (nuovo id) → giocatore bersaglio (vecchio id)
      for (final p in backupPlayers) {
        final playerId = await into(players).insert(PlayersCompanion.insert(
          name: p['name'] as String,
          photoFile: Value(p['photo_file'] as String?),
          colorIndex: Value(p['color_index'] as int? ?? 0),
          ttsPitch: Value((p['tts_pitch'] as num? ?? 1).toDouble()),
          ttsRate: Value((p['tts_rate'] as num? ?? 0.5).toDouble()),
          ttsVoice: Value(p['tts_voice'] as String?),
          createdAt: Value(date(p['created_at'])),
        ));
        if (p['id'] is int) playerIds[p['id'] as int] = playerId;
        for (final d in (p['decks'] as List? ?? const []).cast<Map<String, Object?>>()) {
          await into(playerDecks).insert(PlayerDecksCompanion.insert(
            playerId: playerId,
            name: d['name'] as String,
            scryfallUuid: Value(d['scryfall_uuid'] as String?),
            partnerScryfallUuid: Value(d['partner_scryfall_uuid'] as String?),
            imageFile: Value(d['image_file'] as String?),
            deckId: Value(deckIds[d['deck_id']]),
            lastUsedAt: Value(DateTime.tryParse(d['last_used_at'] as String? ?? '')),
            useCount: Value(d['use_count'] as int? ?? 0),
          ));
        }
        for (final m in (p['media'] as List? ?? const []).cast<Map<String, Object?>>()) {
          final kind = enumByName(PlayerMediaKind.values, m['kind'], PlayerMediaKind.phrase);
          final moments = [...?(m['moments'] as List?)?.map((t) => t.toString())];
          final id = await into(playerMediaItems).insert(PlayerMediaItemsCompanion.insert(
            playerId: playerId,
            kind: kind,
            body: Value(m['text'] as String?),
            file: Value(m['file'] as String?),
            moments: Value(kind == PlayerMediaKind.phrase ? moments : const []),
            // I backup v3 non hanno la categoria: si deduce dai momenti dell'immagine.
            mood: Value(kind == PlayerMediaKind.image
                ? (Mood.values.where((x) => x.name == m['mood']).firstOrNull ?? moodFromLegacyMoments(moments))
                : null),
            createdAt: Value(date(m['created_at'])),
          ));
          if (m['target_player_id'] is int) targets[id] = m['target_player_id'] as int;
        }
      }
      // I bersagli si collegano quando tutti i giocatori hanno il nuovo id.
      for (final MapEntry(key: id, value: oldPlayer) in targets.entries) {
        final target = playerIds[oldPlayer];
        if (target == null) continue;
        await (update(playerMediaItems)..where((x) => x.id.equals(id)))
            .write(PlayerMediaItemsCompanion(targetPlayerId: Value(target)));
      }
    });
    return (lists: backupLists.length, decks: backupDecks.length);
  }
}


/// Nomi dei file media citati in un backup JSON (foto, immagini dei mazzi, immagini e audio).
Set<String> backupMediaFiles(Map<String, Object?> json) => {
      for (final p in (json['players'] as List? ?? const []).cast<Map<String, Object?>>()) ...[
        ?(p['photo_file'] as String?),
        for (final d in (p['decks'] as List? ?? const []).cast<Map<String, Object?>>()) ?(d['image_file'] as String?),
        for (final m in (p['media'] as List? ?? const []).cast<Map<String, Object?>>()) ?(m['file'] as String?),
      ],
    };
