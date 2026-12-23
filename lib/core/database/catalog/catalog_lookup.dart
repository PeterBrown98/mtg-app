import 'package:drift/drift.dart';

import '../user/user_tables.dart';
import 'catalog_database.dart';

/// Dati di catalogo di una stampa, usati da collezione e mazzi (che salvano solo riferimenti).
class CatalogCard {
  const CatalogCard({
    required this.scryfallUuid,
    required this.printingId,
    required this.oracleId,
    required this.oracleUuid,
    required this.name,
    required this.nameIt,
    required this.manaCost,
    required this.typeLine,
    required this.oracleText,
    required this.cmc,
    required this.colors,
    required this.colorIdentity,
    required this.legalMask,
    required this.setCode,
    required this.setName,
    required this.collectorNumber,
    required this.rarity,
    required this.lang,
    required this.priceCents,
    required this.foilPriceCents,
    required this.hasBackImage,
    this.setIconUri,
  });

  final String scryfallUuid;
  final int printingId;
  final int oracleId;
  final String oracleUuid;
  final String name;
  final String? nameIt;
  final String? manaCost;
  final String typeLine;
  final String? oracleText;
  final double cmc;
  final int colors;
  final int colorIdentity;
  final int legalMask;
  final String setCode;
  final String? setName;
  final String collectorNumber;
  final String? rarity;
  final String lang;
  final int? priceCents;
  final int? foilPriceCents;
  final bool hasBackImage;

  /// Icona SVG del set (Scryfall).
  final String? setIconUri;

  String displayName({required bool italian}) => italian ? (nameIt ?? name) : name;

  bool get isLand => typeLine.contains('Land');
  bool get isBasicLand => typeLine.startsWith('Basic Land') || typeLine.startsWith('Basic Snow Land');

  /// Carte ammesse in più copie anche nei formati singleton (terre base, "any number of cards named").
  bool get unlimitedCopies =>
      isBasicLand || (oracleText?.contains('A deck can have any number of cards named') ?? false);

  /// Prezzo unitario per la finitura indicata (con ripiego sull'altra se manca).
  int? priceFor(CardFinish finish) =>
      finish == CardFinish.nonfoil ? (priceCents ?? foilPriceCents) : (foilPriceCents ?? priceCents);
}

extension CatalogLookup on CatalogDatabase {
  static const _columns = 'p.scryfall_uuid, p.id AS printing_id, o.id AS oracle_id, o.oracle_uuid, o.name, '
      't.name AS name_it, o.mana_cost, o.type_line, o.oracle_text, o.cmc, o.colors, o.color_identity, '
      'o.legal_mask, p.set_code, s.name AS set_name, p.collector_number, p.rarity, p.lang, '
      'p.price_eur_cents, p.price_eur_foil_cents, p.has_back_image, s.icon_svg_uri';

  static const _from = 'FROM printings p JOIN oracle_cards o ON o.id = p.oracle_id '
      "LEFT JOIN card_translations t ON t.oracle_id = o.id AND t.lang = 'it' "
      'LEFT JOIN sets s ON s.code = p.set_code';

  static CatalogCard _read(QueryRow r) => CatalogCard(
        scryfallUuid: r.read<String>('scryfall_uuid'),
        printingId: r.read<int>('printing_id'),
        oracleId: r.read<int>('oracle_id'),
        oracleUuid: r.read<String>('oracle_uuid'),
        name: r.read<String>('name'),
        nameIt: r.readNullable<String>('name_it'),
        manaCost: r.readNullable<String>('mana_cost'),
        typeLine: r.read<String>('type_line'),
        oracleText: r.readNullable<String>('oracle_text'),
        cmc: r.read<double>('cmc'),
        colors: r.read<int>('colors'),
        colorIdentity: r.read<int>('color_identity'),
        legalMask: r.read<int>('legal_mask'),
        setCode: r.read<String>('set_code'),
        setName: r.readNullable<String>('set_name'),
        collectorNumber: r.read<String>('collector_number'),
        rarity: r.readNullable<String>('rarity'),
        lang: r.read<String>('lang'),
        priceCents: r.readNullable<int>('price_eur_cents'),
        foilPriceCents: r.readNullable<int>('price_eur_foil_cents'),
        hasBackImage: r.read<int>('has_back_image') == 1,
        setIconUri: r.readNullable<String>('icon_svg_uri'),
      );

  /// Stampe per UUID Scryfall (quelle assenti dal catalogo non compaiono nella mappa).
  Future<Map<String, CatalogCard>> cardsByUuid(Iterable<String> uuids) async {
    final unique = uuids.toSet().toList();
    final result = <String, CatalogCard>{};
    for (var i = 0; i < unique.length; i += 500) {
      final chunk = unique.sublist(i, (i + 500).clamp(0, unique.length));
      final rows = await customSelect(
        'SELECT $_columns $_from WHERE p.scryfall_uuid IN (${List.filled(chunk.length, '?').join(',')})',
        variables: [for (final u in chunk) Variable.withString(u)],
      ).get();
      for (final r in rows) {
        final card = _read(r);
        result[card.scryfallUuid] = card;
      }
    }
    return result;
  }

  /// Prezzo della stampa più economica per carta logica (costo per completare un mazzo).
  Future<Map<String, int?>> minPriceByOracle(Iterable<String> oracleUuids) async {
    final unique = oracleUuids.toSet().toList();
    final result = <String, int?>{};
    for (var i = 0; i < unique.length; i += 500) {
      final chunk = unique.sublist(i, (i + 500).clamp(0, unique.length));
      final rows = await customSelect(
        'SELECT oracle_uuid, min_price_eur_cents FROM oracle_cards '
        'WHERE oracle_uuid IN (${List.filled(chunk.length, '?').join(',')})',
        variables: [for (final u in chunk) Variable.withString(u)],
      ).get();
      for (final r in rows) {
        result[r.read<String>('oracle_uuid')] = r.readNullable<int>('min_price_eur_cents');
      }
    }
    return result;
  }

  /// Stampa per set e numero di collezione.
  Future<CatalogCard?> cardBySetNumber(String setCode, String collectorNumber) async {
    final row = await customSelect(
      'SELECT $_columns $_from WHERE p.set_code = ? AND p.collector_number = ? LIMIT 1',
      variables: [Variable.withString(setCode.toLowerCase()), Variable.withString(collectorNumber)],
    ).getSingleOrNull();
    return row == null ? null : _read(row);
  }

  /// Stampa di default di una carta cercata per nome esatto (inglese, italiano o faccia frontale).
  Future<CatalogCard?> cardByName(String name) async {
    final row = await customSelect(
      'SELECT $_columns $_from WHERE p.id = ('
      'SELECT o2.default_printing_id FROM oracle_cards o2 '
      "LEFT JOIN card_translations t2 ON t2.oracle_id = o2.id AND t2.lang = 'it' "
      'WHERE o2.name = ?1 COLLATE NOCASE OR t2.name = ?1 COLLATE NOCASE '
      "OR o2.name LIKE ?2 ESCAPE '\\' "
      'ORDER BY o2.name = ?1 COLLATE NOCASE DESC LIMIT 1)',
      variables: [Variable.withString(name), Variable.withString('${_escapeLike(name)} // %')],
    ).getSingleOrNull();
    return row == null ? null : _read(row);
  }

  /// Carte con lo slug EDHREC indicato (es. "sol-ring"); per le coppie di comandanti partner
  /// ("tymna-the-weaver-thrasios-triton-hero") restituisce entrambe. Lista vuota se non trovate.
  Future<List<CatalogCard>> cardsByEdhrecSlug(String slug, String Function(String name) slugOf) async {
    Future<List<CatalogCard>> candidates(String s) async {
      final first = s.split('-').first;
      if (first.isEmpty) return const [];
      final rows = await customSelect(
        'SELECT $_columns $_from WHERE p.id IN ('
        "SELECT default_printing_id FROM oracle_cards WHERE name LIKE ? ESCAPE '\\')",
        variables: [Variable.withString('${_escapeLike(first)}%')],
      ).get();
      return rows.map(_read).toList();
    }

    final found = await candidates(slug);
    final exact = found.where((c) => slugOf(c.name) == slug).firstOrNull;
    if (exact != null) return [exact];
    // Coppia di partner: il primo nome è un prefisso dello slug, il resto è il secondo.
    for (final c in found) {
      final prefix = '${slugOf(c.name)}-';
      if (!slug.startsWith(prefix)) continue;
      final rest = slug.substring(prefix.length);
      final second = (await candidates(rest)).where((c2) => slugOf(c2.name) == rest).firstOrNull;
      if (second != null) return [c, second];
    }
    return const [];
  }

  static String _escapeLike(String text) =>
      text.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');
}
