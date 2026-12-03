import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'user_tables.dart';

export 'user_tables.dart';

part 'user_database.g.dart';

/// Dati dell'utente (liste, collezione, mazzi). Mai toccato dagli aggiornamenti del catalogo.
@DriftDatabase(tables: [Lists, ListItems, Decks, DeckCards])
class UserDatabase extends _$UserDatabase {
  UserDatabase(super.executor);

  factory UserDatabase.open(File file) =>
      UserDatabase(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedSystemLists();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Liste di sistema: il nome mostrato è localizzato in base a [ListKind].
  Future<void> _seedSystemLists() async {
    const system = [
      (ListKind.collection, 'Collection'),
      (ListKind.wishlist, 'Wishlist'),
      (ListKind.trade, 'Trade'),
    ];
    await batch((b) {
      for (final (i, (kind, name)) in system.indexed) {
        b.insert(lists, ListsCompanion.insert(name: name, kind: kind, sortOrder: Value(i)));
      }
    });
  }

  Stream<List<UserList>> watchLists() =>
      (select(lists)..orderBy([(l) => OrderingTerm(expression: l.sortOrder)])).watch();
}
