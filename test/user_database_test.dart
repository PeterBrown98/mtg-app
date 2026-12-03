import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/user/user_database.dart';

void main() {
  late UserDatabase db;

  setUp(() => db = UserDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('crea le liste di sistema al primo avvio', () async {
    final lists = await db.watchLists().first;
    expect(lists.map((l) => l.kind), [ListKind.collection, ListKind.wishlist, ListKind.trade]);
  });

  ListItemsCompanion item(int listId) => ListItemsCompanion.insert(
        listId: listId,
        scryfallUuid: 'uuid-1',
        oracleUuid: 'oracle-1',
        setCode: 'cmm',
        collectorNumber: '410',
      );

  test('stessa carta/finitura/condizione/lingua nella stessa lista è unica', () async {
    final listId = (await db.watchLists().first).first.id;
    await db.into(db.listItems).insert(item(listId));
    expect(() => db.into(db.listItems).insert(item(listId)), throwsA(isA<SqliteException>()));
  });

  const solRing = CardRef(scryfallUuid: 'uuid-1', oracleUuid: 'oracle-1', setCode: 'cmm', collectorNumber: '410');
  const solRingOther = CardRef(scryfallUuid: 'uuid-2', oracleUuid: 'oracle-1', setCode: 'c21', collectorNumber: '263');

  test('+1 incrementa la quantità e conta le copie possedute', () async {
    await db.addOneToSystemList(ListKind.collection, solRing);
    await db.addOneToSystemList(ListKind.collection, solRing);
    await db.addOneToSystemList(ListKind.collection, solRingOther);
    await db.addOneToSystemList(ListKind.wishlist, solRing);

    final owned = await db.watchOwned(ListKind.collection, oracleUuid: 'oracle-1', scryfallUuid: 'uuid-1').first;
    expect((owned.total, owned.exact), (3, 2));
    expect((await db.select(db.listItems).get()).length, 3);
  });

  test('liste personalizzate in fondo all\'elenco', () async {
    final id = await db.createList('Binder rossi');
    await db.addOneToList(id, solRing);
    final lists = await db.watchLists().first;
    expect(lists.last.name, 'Binder rossi');
    expect(lists.last.kind, ListKind.custom);
  });

  test('mazzi: creazione e aggiunta carte per board', () async {
    final deckId = await db.createDeck('Atraxa', 'commander');
    await db.addCardToDeck(deckId, solRing);
    await db.addCardToDeck(deckId, solRing);
    await db.addCardToDeck(deckId, solRing, board: DeckBoard.maybeboard);

    final cards = await (db.select(db.deckCards)..where((c) => c.deckId.equals(deckId))).get();
    expect(cards.map((c) => (c.board, c.quantity)), unorderedEquals([(DeckBoard.main, 2), (DeckBoard.maybeboard, 1)]));
    expect((await db.watchDecks().first).single.name, 'Atraxa');
  });

  test('eliminare una lista elimina le sue carte (foreign key)', () async {
    final listId = (await db.watchLists().first).first.id;
    await db.into(db.listItems).insert(item(listId));
    await (db.delete(db.lists)..where((l) => l.id.equals(listId))).go();
    expect(await db.select(db.listItems).get(), isEmpty);
  });
}
