import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/user/user_database.dart';
import 'package:mtg_companion/core/services/backup_archive.dart';
import 'package:mtg_companion/features/players/data/media_store.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';

void main() {
  late UserDatabase db;

  setUp(() => db = UserDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> phrase(int playerId, String text, {int? imageId, List<String> moments = const ['any']}) =>
      db.addPlayerMedia(PlayerMediaItemsCompanion.insert(
        playerId: playerId,
        kind: PlayerMediaKind.phrase,
        body: Value(text),
        imageId: Value(imageId),
        moments: Value(moments),
      ));

  Future<int> image(int playerId, String file, {List<String> moments = const ['any']}) =>
      db.addPlayerMedia(PlayerMediaItemsCompanion.insert(
        playerId: playerId,
        kind: PlayerMediaKind.image,
        file: Value(file),
        moments: Value(moments),
      ));

  test('giocatori: colore a rotazione, conteggi, ordine per nome', () async {
    final marco = await db.createPlayer(' Marco ');
    final anna = await db.createPlayer('anna');
    await db.addPlayerDeck(PlayerDecksCompanion.insert(playerId: marco, name: 'Atraxa'));
    await image(marco, 'a.jpg');
    await phrase(marco, 'Oddio che botta!');
    await phrase(marco, 'Ciao', moments: ['victory', 'victory', ' ']);

    final players = await db.watchPlayers().first;
    expect(players.map((p) => p.name), ['anna', 'Marco']);
    expect(players.map((p) => p.colorIndex), [1, 0]);
    final counts = await db.watchPlayerCounts().first;
    expect(counts[marco], (1, 1, 2));
    expect(counts[anna], (0, 0, 0));
    final media = await db.watchPlayerMedia(marco).first;
    expect(media.firstWhere((m) => m.body == 'Ciao').moments, ['victory']);
  });

  test('mazzi del giocatore: il piÃ¹ usato di recente viene prima', () async {
    final id = await db.createPlayer('Luca');
    final a = await db.addPlayerDeck(PlayerDecksCompanion.insert(playerId: id, name: 'A'));
    final b = await db.addPlayerDeck(PlayerDecksCompanion.insert(playerId: id, name: 'B'));
    await db.markPlayerDeckUsed(a);
    var decks = await db.watchPlayerDecks(id).first;
    expect(decks.map((d) => d.name), ['A', 'B']);
    expect(decks.first.useCount, 1);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await db.markPlayerDeckUsed(b);
    decks = await db.watchPlayerDecks(id).first;
    expect(decks.map((d) => d.name), ['B', 'A']);
  });

  test('immagine abbinata a piÃ¹ frasi; eliminandola le frasi restano', () async {
    final id = await db.createPlayer('Sara');
    final img = await image(id, 'face.jpg');
    await phrase(id, 'uno', imageId: img);
    await phrase(id, 'due', imageId: img);
    expect((await db.watchPlayerMedia(id).first).where((m) => m.imageId == img).length, 2);

    expect(await db.deletePlayerMedia(img), 'face.jpg');
    final left = await db.watchPlayerMedia(id).first;
    expect(left.map((m) => (m.body, m.imageId)), unorderedEquals([('uno', null), ('due', null)]));
  });

  test('eliminando un giocatore si eliminano mazzi e contenuti, con l\'elenco dei file', () async {
    final id = await db.createPlayer('Gio');
    await db.updatePlayer(id, const PlayersCompanion(photoFile: Value('photo.jpg')));
    await db.addPlayerDeck(PlayerDecksCompanion.insert(playerId: id, name: 'X', imageFile: const Value('deck.jpg')));
    await image(id, 'img.jpg');
    final files = await db.deletePlayer(id);
    expect(files, unorderedEquals(['photo.jpg', 'deck.jpg', 'img.jpg']));
    expect(await db.select(db.playerMediaItems).get(), isEmpty);
    expect(await db.select(db.playerDecks).get(), isEmpty);
  });

  test('backup .zip: giocatori, abbinamenti, mazzo collegato e file media', () async {
    final dir = await tempDir();
    addTearDown(() => dir.delete(recursive: true));
    final media = MediaStore(Directory(p.join(dir.path, 'media')));
    await media.dir.create();
    await media.file('photo.jpg').writeAsBytes([1, 2, 3]);
    await media.file('face.jpg').writeAsBytes([4, 5]);

    final deckId = await db.createDeck('Mazzo', 'commander');
    final id = await db.createPlayer('Marco');
    await db.updatePlayer(id, const PlayersCompanion(photoFile: Value('photo.jpg'), ttsPitch: Value(1.4)));
    await db.addPlayerDeck(PlayerDecksCompanion.insert(playerId: id, name: 'Atraxa', deckId: Value(deckId)));
    final img = await image(id, 'face.jpg', moments: ['bigHit']);
    await phrase(id, 'Oddio che botta!', imageId: img, moments: ['commanderTaken']);

    final zip = await buildBackupArchive(db, media.dir);

    // Ripristino su un altro dispositivo con un file estraneo nella cartella media.
    final other = UserDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    final otherMedia = Directory(p.join(dir.path, 'other'));
    await otherMedia.create();
    await File(p.join(otherMedia.path, 'stale.jpg')).writeAsBytes([9]);
    await restoreBackupBytes(other, otherMedia, zip);

    final player = (await other.watchPlayers().first).single;
    expect((player.name, player.photoFile, player.ttsPitch), ('Marco', 'photo.jpg', 1.4));
    final deck = (await other.watchPlayerDecks(player.id).first).single;
    final newDeckId = (await other.watchDecks().first).single.id;
    expect(deck.deckId, newDeckId);
    final items = await other.watchPlayerMedia(player.id).first;
    final newImg = items.firstWhere((m) => m.kind == PlayerMediaKind.image);
    final newPhrase = items.firstWhere((m) => m.kind == PlayerMediaKind.phrase);
    expect(newPhrase.imageId, newImg.id);
    expect(newPhrase.moments, ['commanderTaken']);
    expect(otherMedia.listSync().map((f) => p.basename(f.path)), unorderedEquals(['photo.jpg', 'face.jpg']));
    expect(await File(p.join(otherMedia.path, 'photo.jpg')).readAsBytes(), [1, 2, 3]);
  });

  test('backup .json delle versioni precedenti ancora importabile', () async {
    final dir = await tempDir();
    addTearDown(() => dir.delete(recursive: true));
    final json = '{"app":"mtg_companion","backup_version":2,"lists":[],"decks":[{"name":"D","format":"commander","cards":[]}]}';
    final result = await restoreBackupBytes(db, dir, Uint8List.fromList(json.codeUnits));
    expect(result.decks, 1);
    expect(await db.watchPlayers().first, isEmpty);
  });

  test('migrazione v3 → v4: aggiunta la voce del giocatore, dati conservati', () async {
    final v1 = File('test/fixtures/user_db_v1.sql').readAsStringSync();
    final old = UserDatabase(NativeDatabase.memory(setup: (raw) {
      for (final stmt in v1.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty)) {
        raw.execute(stmt);
      }
      // Tabelle come create dalla v3 (senza tts_voice).
      raw.execute('ALTER TABLE deck_cards RENAME COLUMN category TO tags');
      raw.execute("UPDATE deck_cards SET tags = '[]'");
      raw.execute('CREATE TABLE deck_tags (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, sort_order INTEGER NOT NULL DEFAULT 0)');
      raw.execute('CREATE TABLE players (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, photo_file TEXT NULL, '
          'color_index INTEGER NOT NULL DEFAULT 0, tts_pitch REAL NOT NULL DEFAULT 1.0, tts_rate REAL NOT NULL DEFAULT 0.5, '
          'created_at INTEGER NOT NULL DEFAULT 0)');
      raw.execute('CREATE TABLE player_decks (id INTEGER PRIMARY KEY AUTOINCREMENT, player_id INTEGER NOT NULL, name TEXT NOT NULL, '
          'scryfall_uuid TEXT NULL, partner_scryfall_uuid TEXT NULL, image_file TEXT NULL, deck_id INTEGER NULL, '
          'last_used_at INTEGER NULL, use_count INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL DEFAULT 0)');
      raw.execute('CREATE TABLE player_media (id INTEGER PRIMARY KEY AUTOINCREMENT, player_id INTEGER NOT NULL, kind TEXT NOT NULL, '
          "text TEXT NULL, file TEXT NULL, image_id INTEGER NULL, moments TEXT NOT NULL DEFAULT '[]', created_at INTEGER NOT NULL DEFAULT 0)");
      raw.execute("INSERT INTO players (name, tts_pitch, created_at) VALUES ('Marco', 0.8, '2026-01-01T00:00:00.000')");
      raw.execute('PRAGMA user_version = 3');
    }));
    addTearDown(old.close);
    final player = (await old.watchPlayers().first).single;
    expect((player.name, player.ttsPitch, player.ttsVoice), ('Marco', 0.8, null));
    await old.updatePlayer(player.id, const PlayersCompanion(ttsVoice: Value('it-it-x-itd-local')));
    expect((await old.watchPlayers().first).single.ttsVoice, 'it-it-x-itd-local');
  });
}
