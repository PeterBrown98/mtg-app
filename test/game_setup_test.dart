import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/user/user_database.dart';
import 'package:mtg_companion/core/theme/app_theme.dart';
import 'package:mtg_companion/features/lifetap/game_setup.dart';

void main() {
  test('configurazione della partita: salvataggio JSON', () {
    const setup = GameSetup(
      players: 3,
      life: 30,
      commanderDamage: false,
      turnTracking: true,
      seats: [(playerId: 4, deckId: 9), null, (playerId: 2, deckId: null)],
    );
    final back = GameSetup.fromJson(setup.toJson());
    expect(back.toJson(), setup.toJson());
  });

  test('posti dall\'ultima configurazione: eliminati → ospite / nessun mazzo', () async {
    final db = UserDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final marco = await db.createPlayer('Marco');
    final deck = await db.addPlayerDeck(PlayerDecksCompanion.insert(playerId: marco, name: 'Atraxa'));
    final other = await db.addPlayerDeck(PlayerDecksCompanion.insert(playerId: marco, name: 'Krenko'));
    await db.deletePlayerDeck(other);
    final seats = await resolveSeats(
      db,
      GameSetup(seats: [(playerId: marco, deckId: deck), (playerId: 99, deckId: null), (playerId: marco, deckId: other)]),
    );
    expect(seats[0]?.player.name, 'Marco');
    expect(seats[0]?.deck?.name, 'Atraxa');
    expect(seats[1], isNull);
    expect((seats[2]?.player.id, seats[2]?.deck), (marco, null));
  });

  test('temi: chiave salvata → palette, sconosciuta → Notte', () {
    expect(AppPalette.parse('foresta'), AppPalette.foresta);
    expect(AppPalette.parse('boh'), AppPalette.notte);
    expect(AppPalette.parse(null), AppPalette.notte);
    expect(AppPalette.pianura.brightness.name, 'light');
  });

  test('scambio di posti e cambio di mazzo nella configurazione salvata', () {
    const setup = GameSetup(players: 3, seats: [(playerId: 1, deckId: 10), null, (playerId: 2, deckId: null)]);
    final swapped = setup.swapSeats(0, 2);
    expect(swapped.seats, [(playerId: 2, deckId: null), null, (playerId: 1, deckId: 10)]);
    expect(swapped.withDeck(0, 2, 7).seats.first, (playerId: 2, deckId: 7));
    expect(swapped.withDeck(0, 1, 7).seats.first, (playerId: 2, deckId: null), reason: 'al posto siede un altro');
  });
}
