import 'package:flutter/foundation.dart';

/// Come confrontare i colori selezionati con quelli della carta.
enum ColorMatch { exact, including, atMost }

enum SearchSort { relevance, name, cmc, priceAsc, priceDesc }

/// Come combinare più condizioni: tutte (E) o almeno una (O).
enum MatchMode { all, any }

/// Condizione sul testo della carta. Le parti tra virgolette sono frasi esatte, le altre
/// parole devono comparire tutte (anche come inizio di parola), in qualsiasi ordine.
/// Con [exclude] la carta NON deve contenere il testo.
@immutable
class TextRule {
  const TextRule(this.text, {this.exclude = false});
  final String text;
  final bool exclude;

  bool get isEmpty => text.trim().isEmpty;

  TextRule copyWith({String? text, bool? exclude}) => TextRule(text ?? this.text, exclude: exclude ?? this.exclude);

  @override
  bool operator ==(Object other) => other is TextRule && other.text == text && other.exclude == exclude;

  @override
  int get hashCode => Object.hash(text, exclude);

  @override
  String toString() => '${exclude ? '-' : '+'}$text';
}

/// Tipi principali filtrabili (bit nella maschera [SearchQuery.types]).
enum CardType {
  creature('Creature'),
  instant('Instant'),
  sorcery('Sorcery'),
  artifact('Artifact'),
  enchantment('Enchantment'),
  planeswalker('Planeswalker'),
  land('Land'),
  battle('Battle'),
  legendary('Legendary');

  const CardType(this.typeLine);

  /// Parola cercata nella type line inglese.
  final String typeLine;
  int get bit => 1 << index;
}

enum Rarity {
  common,
  uncommon,
  rare,
  mythic,
  special;

  int get bit => 1 << index;
}

/// Ricerca e filtri della schermata Cerca. Immutabile e confrontabile per valore
/// (usata come chiave dei provider family).
@immutable
class SearchQuery {
  const SearchQuery({
    this.text = '',
    this.colors = 0,
    this.colorless = false,
    this.colorMatch = ColorMatch.including,
    this.identity,
    this.types = 0,
    this.excludedTypes = 0,
    this.typeMode = MatchMode.all,
    this.subtype = '',
    this.cmcMin,
    this.cmcMax,
    this.rarities = 0,
    this.setCode,
    this.format,
    this.textRules = const [],
    this.textMode = MatchMode.all,
    this.powerMin,
    this.powerMax,
    this.toughnessMin,
    this.toughnessMax,
    this.gameChanger = false,
    this.reserved = false,
    this.priceMinCents,
    this.priceMaxCents,
    this.sort = SearchSort.relevance,
    this.italian = false,
  });

  /// Testo cercato nel nome (inglese e italiano).
  final String text;

  /// Bitmask dei colori selezionati.
  final int colors;

  /// Solo carte incolori (ignora [colors]).
  final bool colorless;
  final ColorMatch colorMatch;

  /// Identità di colore massima (Commander): null = filtro disattivo.
  final int? identity;

  /// Bitmask di [CardType] richiesti: tutti o almeno uno secondo [typeMode].
  final int types;

  /// Bitmask di [CardType] esclusi: la carta non deve averne nessuno.
  final int excludedTypes;
  final MatchMode typeMode;

  /// Sottotipi o parole libere nella type line (inglese o italiana); più valori separati
  /// da virgola valgono come alternative ("Elfo, Goblin").
  final String subtype;
  final int? cmcMin;
  final int? cmcMax;

  /// Bitmask di [Rarity]: almeno una stampa con una delle rarità.
  final int rarities;
  final String? setCode;

  /// Chiave del formato (vedi kFormats): solo carte legali.
  final String? format;
  /// Condizioni sul testo della carta, combinate secondo [textMode] (le esclusioni valgono sempre).
  final List<TextRule> textRules;
  final MatchMode textMode;

  /// Forza e costituzione (solo valori numerici; per le bifronte basta una faccia).
  final int? powerMin;
  final int? powerMax;
  final int? toughnessMin;
  final int? toughnessMax;

  /// Solo carte della lista Game Changers (bracket Commander) / della Reserved List.
  final bool gameChanger;
  final bool reserved;
  final int? priceMinCents;
  final int? priceMaxCents;
  final SearchSort sort;

  /// Nomi, ordinamento e testi in italiano (impostazione "Lingua dati carte").
  final bool italian;

  static const empty = SearchQuery();

  /// Numero di filtri attivi (escluso testo e ordinamento), per il badge.
  int get activeFilterCount => [
        colors != 0 || colorless,
        identity != null,
        types != 0 || excludedTypes != 0,
        subtype.trim().isNotEmpty,
        cmcMin != null || cmcMax != null,
        rarities != 0,
        setCode != null,
        format != null,
        textRules.any((r) => !r.isEmpty),
        powerMin != null || powerMax != null || toughnessMin != null || toughnessMax != null,
        gameChanger || reserved,
        priceMinCents != null || priceMaxCents != null,
      ].where((active) => active).length;

  /// Stessa ricerca senza filtri (mantiene testo, ordinamento e lingua).
  SearchQuery withoutFilters() => SearchQuery(text: text, sort: sort, italian: italian);

  SearchQuery copyWith({
    String? text,
    int? colors,
    bool? colorless,
    ColorMatch? colorMatch,
    ValueGetter<int?>? identity,
    int? types,
    int? excludedTypes,
    MatchMode? typeMode,
    String? subtype,
    ValueGetter<int?>? cmcMin,
    ValueGetter<int?>? cmcMax,
    int? rarities,
    ValueGetter<String?>? setCode,
    ValueGetter<String?>? format,
    List<TextRule>? textRules,
    MatchMode? textMode,
    ValueGetter<int?>? powerMin,
    ValueGetter<int?>? powerMax,
    ValueGetter<int?>? toughnessMin,
    ValueGetter<int?>? toughnessMax,
    bool? gameChanger,
    bool? reserved,
    ValueGetter<int?>? priceMinCents,
    ValueGetter<int?>? priceMaxCents,
    SearchSort? sort,
    bool? italian,
  }) =>
      SearchQuery(
        text: text ?? this.text,
        colors: colors ?? this.colors,
        colorless: colorless ?? this.colorless,
        colorMatch: colorMatch ?? this.colorMatch,
        identity: identity != null ? identity() : this.identity,
        types: types ?? this.types,
        excludedTypes: excludedTypes ?? this.excludedTypes,
        typeMode: typeMode ?? this.typeMode,
        subtype: subtype ?? this.subtype,
        cmcMin: cmcMin != null ? cmcMin() : this.cmcMin,
        cmcMax: cmcMax != null ? cmcMax() : this.cmcMax,
        rarities: rarities ?? this.rarities,
        setCode: setCode != null ? setCode() : this.setCode,
        format: format != null ? format() : this.format,
        textRules: textRules ?? this.textRules,
        textMode: textMode ?? this.textMode,
        powerMin: powerMin != null ? powerMin() : this.powerMin,
        powerMax: powerMax != null ? powerMax() : this.powerMax,
        toughnessMin: toughnessMin != null ? toughnessMin() : this.toughnessMin,
        toughnessMax: toughnessMax != null ? toughnessMax() : this.toughnessMax,
        gameChanger: gameChanger ?? this.gameChanger,
        reserved: reserved ?? this.reserved,
        priceMinCents: priceMinCents != null ? priceMinCents() : this.priceMinCents,
        priceMaxCents: priceMaxCents != null ? priceMaxCents() : this.priceMaxCents,
        sort: sort ?? this.sort,
        italian: italian ?? this.italian,
      );

  (Object?, Object?, Object?, Object?, Object?, Object?, Object?, Object?, Object?) get _key => (
        text,
        (colors, colorless, colorMatch, identity),
        (types, excludedTypes, typeMode, subtype),
        (cmcMin, cmcMax, powerMin, powerMax, toughnessMin, toughnessMax),
        (rarities, gameChanger, reserved),
        (setCode, format),
        (Object.hashAll(textRules), textRules.length, textMode, textRules.join('\u0001')),
        (priceMinCents, priceMaxCents),
        (sort, italian),
      );

  @override
  bool operator ==(Object other) => other is SearchQuery && other._key == _key;

  @override
  int get hashCode => _key.hashCode;
}
