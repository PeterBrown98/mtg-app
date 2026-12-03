import 'package:flutter/foundation.dart';

/// Come confrontare i colori selezionati con quelli della carta.
enum ColorMatch { exact, including, atMost }

enum SearchSort { relevance, name, cmc, priceAsc, priceDesc }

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
    this.subtype = '',
    this.cmcMin,
    this.cmcMax,
    this.rarities = 0,
    this.setCode,
    this.format,
    this.oracleText = '',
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

  /// Bitmask di [CardType]: la carta deve avere tutti i tipi selezionati.
  final int types;

  /// Sottotipo o parola libera nella type line (inglese o italiana).
  final String subtype;
  final int? cmcMin;
  final int? cmcMax;

  /// Bitmask di [Rarity]: almeno una stampa con una delle rarità.
  final int rarities;
  final String? setCode;

  /// Chiave del formato (vedi kFormats): solo carte legali.
  final String? format;
  final String oracleText;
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
        types != 0,
        subtype.trim().isNotEmpty,
        cmcMin != null || cmcMax != null,
        rarities != 0,
        setCode != null,
        format != null,
        oracleText.trim().isNotEmpty,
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
    String? subtype,
    ValueGetter<int?>? cmcMin,
    ValueGetter<int?>? cmcMax,
    int? rarities,
    ValueGetter<String?>? setCode,
    ValueGetter<String?>? format,
    String? oracleText,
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
        subtype: subtype ?? this.subtype,
        cmcMin: cmcMin != null ? cmcMin() : this.cmcMin,
        cmcMax: cmcMax != null ? cmcMax() : this.cmcMax,
        rarities: rarities ?? this.rarities,
        setCode: setCode != null ? setCode() : this.setCode,
        format: format != null ? format() : this.format,
        oracleText: oracleText ?? this.oracleText,
        priceMinCents: priceMinCents != null ? priceMinCents() : this.priceMinCents,
        priceMaxCents: priceMaxCents != null ? priceMaxCents() : this.priceMaxCents,
        sort: sort ?? this.sort,
        italian: italian ?? this.italian,
      );

  (Object?, Object?, Object?, Object?, Object?, Object?, Object?, Object?, Object?) get _key => (
        text,
        (colors, colorless, colorMatch, identity),
        (types, subtype),
        (cmcMin, cmcMax),
        rarities,
        (setCode, format),
        oracleText,
        (priceMinCents, priceMaxCents),
        (sort, italian),
      );

  @override
  bool operator ==(Object other) => other is SearchQuery && other._key == _key;

  @override
  int get hashCode => _key.hashCode;
}
