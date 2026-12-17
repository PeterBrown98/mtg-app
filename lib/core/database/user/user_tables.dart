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

/// Cartelle (e sottocartelle) dei mazzi.
@DataClassName('DeckFolder')
class DeckFolders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Cartella che la contiene (null = radice).
  IntColumn get parentId => integer().nullable().references(DeckFolders, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Deck')
class Decks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get format => text()();

  /// Cartella del mazzo (null = radice).
  IntColumn get folderId => integer().nullable().references(DeckFolders, #id, onDelete: KeyAction.setNull)();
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

/// Profilo di un giocatore per il Lifetap (Modulo 7).
@DataClassName('Player')
class Players extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Nome del file della foto nella cartella media dell'app.
  TextColumn get photoFile => text().nullable()();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();

  /// Voce della sintesi vocale: tono (0,5–2) e velocità (0,1–1, 0,5 normale).
  RealColumn get ttsPitch => real().withDefault(const Constant(1.0))();
  RealColumn get ttsRate => real().withDefault(const Constant(0.5))();

  /// Voce della sintesi vocale (nome della voce di sistema); null = voce predefinita.
  TextColumn get ttsVoice => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Mazzo giocato da un giocatore, con l'immagine da mostrare nel box del Lifetap.
@DataClassName('PlayerDeck')
class PlayerDecks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playerId => integer().references(Players, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  /// Illustrazione di una carta del catalogo (es. il comandante) ed eventuale partner.
  TextColumn get scryfallUuid => text().nullable()();
  TextColumn get partnerScryfallUuid => text().nullable()();

  /// In alternativa, un'immagine caricata (file nella cartella media).
  TextColumn get imageFile => text().nullable()();

  /// Mazzo dell'app collegato.
  IntColumn get deckId => integer().nullable().references(Decks, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
  IntColumn get useCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

enum PlayerMediaKind { image, phrase }

/// Categoria di un'immagine (e dei momenti): positiva, negativa o neutra.
/// Il nome è la chiave salvata nel database: non rinominare.
enum Mood { positive, negative, neutral }

/// Immagine o frase di un giocatore. Le immagini hanno una categoria ([Mood]), le frasi
/// uno o più momenti della partita ed eventualmente un giocatore bersaglio.
@DataClassName('PlayerMedia')
class PlayerMediaItems extends Table {
  @override
  String get tableName => 'player_media';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get playerId => integer().references(Players, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<PlayerMediaKind>()();

  /// Testo della frase (letto dalla sintesi vocale, o didascalia di un audio).
  TextColumn get body => text().named('text').nullable()();

  /// File nella cartella media: l'immagine, o l'audio di una frase.
  TextColumn get file => text().nullable()();

  /// Non più usato (da v5 le immagini si scelgono per categoria): resta per compatibilità.
  IntColumn get imageId =>
      integer().nullable().references(PlayerMediaItems, #id, onDelete: KeyAction.setNull)();

  /// Solo per le frasi: momenti (chiavi di `Moment`), array JSON.
  TextColumn get moments => text().map(const TagListConverter()).withDefault(const Constant('[]'))();

  /// Solo per le immagini: categoria (v5).
  TextColumn get mood => textEnum<Mood>().nullable()();

  /// Solo per le frasi: la frase parte solo contro (o a causa di) questo giocatore (v5).
  IntColumn get targetPlayerId => integer().nullable().references(Players, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
