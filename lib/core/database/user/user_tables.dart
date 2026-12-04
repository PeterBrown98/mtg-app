import 'dart:convert';

import 'package:drift/drift.dart';

/// Tipo di lista. Le liste di sistema vengono create al primo avvio.
enum ListKind { collection, wishlist, trade, custom }

enum CardFinish { nonfoil, foil, etched }

enum CardCondition { nm, ex, gd, lp, pl, po }

enum DeckBoard { main, sideboard, maybeboard, commander }

/// Riferimento "leggero" a una stampa del catalogo: sopravvive alla sostituzione
/// di catalog.db (nessuna foreign key tra i due database).
mixin CatalogCardRef on Table {
  TextColumn get scryfallUuid => text()();
  TextColumn get oracleUuid => text()();
  TextColumn get setCode => text()();
  TextColumn get collectorNumber => text()();

  /// true se la carta non è più presente nel catalogo dopo un aggiornamento.
  BoolColumn get isOrphan => boolean().withDefault(const Constant(false))();
}

@DataClassName('UserList')
class Lists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<ListKind>()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('ListItem')
@TableIndex(name: 'idx_list_items_oracle', columns: {#oracleUuid})
class ListItems extends Table with CatalogCardRef {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId => integer().references(Lists, #id, onDelete: KeyAction.cascade)();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get finish => textEnum<CardFinish>().withDefault(Constant(CardFinish.nonfoil.name))();
  TextColumn get condition => textEnum<CardCondition>().withDefault(Constant(CardCondition.nm.name))();
  TextColumn get language => text().withDefault(const Constant('en'))();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {listId, scryfallUuid, finish, condition, language},
      ];
}

@DataClassName('Deck')
class Decks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get format => text()();
  TextColumn get description => text().nullable()();
  TextColumn get coverScryfallUuid => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DeckCard')
@TableIndex(name: 'idx_deck_cards_oracle', columns: {#oracleUuid})
class DeckCards extends Table with CatalogCardRef {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get deckId => integer().references(Decks, #id, onDelete: KeyAction.cascade)();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get finish => textEnum<CardFinish>().withDefault(Constant(CardFinish.nonfoil.name))();
  TextColumn get board => textEnum<DeckBoard>().withDefault(Constant(DeckBoard.main.name))();

  /// Tag della carta nel mazzo (es. Ramp, Draw), salvati come array JSON.
  TextColumn get tags => text().map(const TagListConverter()).withDefault(const Constant('[]'))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {deckId, scryfallUuid, board, finish},
      ];
}

/// Elenco dei tag proposti per le carte dei mazzi, comune a tutti i mazzi.
@DataClassName('DeckTag')
class DeckTags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Tag di default creati al primo avvio (modificabili dalle impostazioni).
const kDefaultDeckTags = ['Draw', 'Land', 'Ramp', '+1/+1', 'Interaction', 'Recursion', 'Landfall', 'Support'];

class TagListConverter extends TypeConverter<List<String>, String> {
  const TagListConverter();

  @override
  List<String> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb);
    return decoded is List ? [for (final t in decoded) t.toString()] : const [];
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
