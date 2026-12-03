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

  test('eliminare una lista elimina le sue carte (foreign key)', () async {
    final listId = (await db.watchLists().first).first.id;
    await db.into(db.listItems).insert(item(listId));
    await (db.delete(db.lists)..where((l) => l.id.equals(listId))).go();
    expect(await db.select(db.listItems).get(), isEmpty);
  });
}
