import 'package:drift/drift.dart';

import '../../../core/database/catalog/catalog_constants.dart';
import '../../../core/database/catalog/catalog_database.dart';
import 'search_query.dart';

/// Riga dei risultati di ricerca (carta logica + stampa da mostrare).
class CardSummary {
  const CardSummary({
    required this.oracleId,
    required this.name,
    required this.nameIt,
    required this.manaCost,
    required this.typeLine,
    required this.printingId,
    required this.scryfallUuid,
    required this.hasBackImage,
    required this.priceCents,
    required this.foilPriceCents,
  });

  final int oracleId;
  final String name;
  final String? nameIt;
  final String? manaCost;
  final String typeLine;
  final int printingId;
  final String scryfallUuid;
  final bool hasBackImage;
  final int? priceCents;
  final int? foilPriceCents;

  String displayName({required bool italian}) => italian ? (nameIt ?? name) : name;

  /// Prezzo da mostrare: non-foil, altrimenti foil.
  int? get displayPriceCents => priceCents ?? foilPriceCents;
}

/// Espansione per il filtro set.
class SetInfo {
  const SetInfo({required this.code, required this.name, this.year, this.cardCount});
  final String code;
  final String name;
  final int? year;
  final int? cardCount;
}

/// Query SQL della ricerca carte sul catalogo (FTS5 + filtri su colonne indicizzate).
class CardSearchRepository {
  CardSearchRepository(this._db);

  final CatalogDatabase _db;
  static const pageSize = 60;

  /// Lunghezza minima per la ricerca trigram; sotto si usa LIKE sul prefisso.
  static const _trigramMinLength = 3;

  static const _from = 'FROM oracle_cards o '
      "LEFT JOIN card_translations t ON t.oracle_id = o.id AND t.lang = 'it'";

  Future<int> count(SearchQuery query) async {
    final where = _where(query);
    final row = await _db
        .customSelect('SELECT COUNT(*) AS c $_from ${where.sql}', variables: where.vars)
        .getSingle();
    return row.read<int>('c');
  }

  Future<List<CardSummary>> page(SearchQuery query, int page) async {
    final where = _where(query);
    final order = _orderBy(query);

    // Con il filtro per set si mostra la stampa di quel set.
    final (printingExpr, printingVars) = query.setCode == null
        ? ('o.default_printing_id', <Variable>[])
        : (
            'COALESCE((SELECT pr.id FROM printings pr WHERE pr.oracle_id = o.id AND pr.set_code = ? '
                'ORDER BY pr.is_promo, CAST(pr.collector_number AS INTEGER) LIMIT 1), o.default_printing_id)',
            [Variable.withString(query.setCode!)],
          );

    final rows = await _db.customSelect(
      'SELECT o.id, o.name, t.name AS name_it, o.mana_cost, o.type_line, '
      'p.id AS printing_id, p.scryfall_uuid, p.has_back_image, p.price_eur_cents, p.price_eur_foil_cents '
      '$_from JOIN printings p ON p.id = $printingExpr '
      '${where.sql} ORDER BY ${order.sql} LIMIT ? OFFSET ?',
      variables: [
        ...printingVars,
        ...where.vars,
        ...order.vars,
        Variable.withInt(pageSize),
        Variable.withInt(page * pageSize),
      ],
    ).get();

    return [
      for (final r in rows)
        CardSummary(
          oracleId: r.read<int>('id'),
          name: r.read<String>('name'),
          nameIt: r.readNullable<String>('name_it'),
          manaCost: r.readNullable<String>('mana_cost'),
          typeLine: r.read<String>('type_line'),
          printingId: r.read<int>('printing_id'),
          scryfallUuid: r.read<String>('scryfall_uuid'),
          hasBackImage: r.read<int>('has_back_image') == 1,
          priceCents: r.readNullable<int>('price_eur_cents'),
          foilPriceCents: r.readNullable<int>('price_eur_foil_cents'),
        ),
    ];
  }

  /// Set presenti nel catalogo, dal più recente.
  Future<List<SetInfo>> sets() async {
    final rows = await (_db.select(_db.sets)
          ..orderBy([(s) => OrderingTerm.desc(s.releasedAt), (s) => OrderingTerm.asc(s.name)]))
        .get();
    return [
      for (final s in rows)
        SetInfo(
          code: s.code ?? '',
          name: s.name,
          year: DateTime.tryParse(s.releasedAt ?? '')?.year,
          cardCount: s.cardCount,
        ),
    ];
  }

  // ------------------------------------------------------------------ SQL

  _Sql _where(SearchQuery q) {
    final conds = <String>[];
    final vars = <Variable>[];

    final text = q.text.trim();
    if (text.isNotEmpty) {
      if (text.length >= _trigramMinLength) {
        conds.add('o.id IN (SELECT rowid FROM names_fts WHERE names_fts MATCH ?)');
        vars.add(Variable.withString(_ftsPhrase(text)));
      } else {
        conds.add(r"(o.name LIKE ? ESCAPE '\' OR t.name LIKE ? ESCAPE '\')");
        final prefix = '${_escapeLike(text)}%';
        vars.addAll([Variable.withString(prefix), Variable.withString(prefix)]);
      }
    }

    if (q.colorless) {
      conds.add('o.colors = 0');
    } else if (q.colors != 0) {
      switch (q.colorMatch) {
        case ColorMatch.exact:
          conds.add('o.colors = ?');
          vars.add(Variable.withInt(q.colors));
        case ColorMatch.including:
          conds.add('(o.colors & ?) = ?');
          vars.addAll([Variable.withInt(q.colors), Variable.withInt(q.colors)]);
        case ColorMatch.atMost:
          conds.add('(o.colors & ?) = 0');
          vars.add(Variable.withInt(~q.colors & 31));
      }
    }

    if (q.identity case final identity?) {
      conds.add('(o.color_identity & ?) = 0');
      vars.add(Variable.withInt(~identity & 31));
    }

    for (final type in CardType.values) {
      if (q.types & type.bit != 0) {
        conds.add('o.type_line LIKE ?');
        vars.add(Variable.withString('%${type.typeLine}%'));
      }
    }

    final subtype = q.subtype.trim();
    if (subtype.isNotEmpty) {
      conds.add(r"(o.type_line LIKE ? ESCAPE '\' OR t.type_line LIKE ? ESCAPE '\')");
      final pattern = '%${_escapeLike(subtype)}%';
      vars.addAll([Variable.withString(pattern), Variable.withString(pattern)]);
    }

    if (q.cmcMin case final min?) {
      conds.add('o.cmc >= ?');
      vars.add(Variable.withReal(min.toDouble()));
    }
    if (q.cmcMax case final max?) {
      conds.add('o.cmc <= ?');
      vars.add(Variable.withReal(max.toDouble()));
    }

    if (q.rarities != 0) {
      final names = [
        for (final r in Rarity.values)
          if (q.rarities & r.bit != 0) ...(r == Rarity.special ? ['special', 'bonus'] : [r.name]),
      ];
      conds.add('EXISTS (SELECT 1 FROM printings pr WHERE pr.oracle_id = o.id '
          'AND pr.rarity IN (${List.filled(names.length, '?').join(', ')}))');
      vars.addAll(names.map(Variable.withString));
    }

    if (q.setCode case final set?) {
      conds.add('EXISTS (SELECT 1 FROM printings pr WHERE pr.oracle_id = o.id AND pr.set_code = ?)');
      vars.add(Variable.withString(set));
    }

    if (q.format case final format?) {
      conds.add('(o.legal_mask & ?) != 0');
      vars.add(Variable.withInt(formatBit(format)));
    }

    final oracleText = q.oracleText.trim();
    if (oracleText.isNotEmpty) {
      final words = oracleText.split(RegExp(r'\s+')).map((w) => '${_ftsPhrase(w)}*').join(' AND ');
      conds.add('o.id IN (SELECT rowid FROM text_fts WHERE text_fts MATCH ?)');
      vars.add(Variable.withString('{oracle_text text_it} : ($words)'));
    }

    if (q.priceMinCents case final min?) {
      conds.add('o.min_price_eur_cents >= ?');
      vars.add(Variable.withInt(min));
    }
    if (q.priceMaxCents case final max?) {
      conds.add('o.min_price_eur_cents <= ?');
      vars.add(Variable.withInt(max));
    }

    return _Sql(conds.isEmpty ? '' : 'WHERE ${conds.join(' AND ')}', vars);
  }

  _Sql _orderBy(SearchQuery q) {
    final name = q.italian ? 'COALESCE(t.name, o.name)' : 'o.name';
    switch (q.sort) {
      case SearchSort.relevance:
        final text = q.text.trim();
        const popularity = 'o.edhrec_rank IS NULL, o.edhrec_rank, o.name';
        if (text.isEmpty) return const _Sql(popularity, []);
        // Prima il nome esatto, poi i nomi che iniziano con il testo, poi i più giocati.
        final prefix = '${_escapeLike(text)}%';
        return _Sql(
          'CASE WHEN o.name = ? COLLATE NOCASE OR t.name = ? COLLATE NOCASE THEN 0 '
          r"WHEN o.name LIKE ? ESCAPE '\' OR t.name LIKE ? ESCAPE '\' THEN 1 ELSE 2 END, "
          '$popularity',
          [
            Variable.withString(text),
            Variable.withString(text),
            Variable.withString(prefix),
            Variable.withString(prefix),
          ],
        );
      case SearchSort.name:
        return _Sql('$name COLLATE NOCASE', const []);
      case SearchSort.cmc:
        return _Sql('o.cmc, $name COLLATE NOCASE', const []);
      case SearchSort.priceAsc:
        return const _Sql('o.min_price_eur_cents IS NULL, o.min_price_eur_cents, o.name', []);
      case SearchSort.priceDesc:
        return const _Sql('o.min_price_eur_cents IS NULL, o.min_price_eur_cents DESC, o.name', []);
    }
  }

  /// Frase FTS5 tra virgolette (le virgolette interne vanno raddoppiate).
  static String _ftsPhrase(String text) => '"${text.replaceAll('"', '""')}"';

  static String _escapeLike(String text) =>
      text.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');
}

class _Sql {
  const _Sql(this.sql, this.vars);
  final String sql;
  final List<Variable> vars;
}
