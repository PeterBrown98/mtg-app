import 'package:drift/drift.dart';

import '../../../core/database/catalog/catalog_database.dart';

enum TrendInterval {
  day('price_1d_cents'),
  week('price_7d_cents'),
  month('price_30d_cents');

  const TrendInterval(this.column);

  /// Colonna di price_trends con il prezzo passato.
  final String column;
}

enum TrendDirection { winners, losers }

/// Ordinamento: [relevance] = variazione in € pesata dalla percentuale (al massimo 100%),
/// così +100 € su una carta da 2000 € (+5%) conta come +5 € su una da 5 € (+100%), e i salti
/// delle carte da pochi centesimi non dominano.
enum TrendMetric { relevance, absolute, percent }

class TrendQuery {
  const TrendQuery({
    this.interval = TrendInterval.week,
    this.direction = TrendDirection.winners,
    this.metric = TrendMetric.relevance,
    this.minPriceCents = 100,
    this.maxPriceCents,
  });

  final TrendInterval interval;
  final TrendDirection direction;
  final TrendMetric metric;

  /// Esclude le carte sotto questa soglia (rumore statistico sulle carte da pochi centesimi).
  final int minPriceCents;

  /// Esclude le carte sopra questa soglia (null = nessun limite).
  final int? maxPriceCents;

  TrendQuery copyWith({
    TrendInterval? interval,
    TrendDirection? direction,
    TrendMetric? metric,
    int? minPriceCents,
    int? Function()? maxPriceCents,
  }) =>
      TrendQuery(
        interval: interval ?? this.interval,
        direction: direction ?? this.direction,
        metric: metric ?? this.metric,
        minPriceCents: minPriceCents ?? this.minPriceCents,
        maxPriceCents: maxPriceCents != null ? maxPriceCents() : this.maxPriceCents,
      );

  @override
  bool operator ==(Object other) =>
      other is TrendQuery &&
      other.interval == interval &&
      other.direction == direction &&
      other.metric == metric &&
      other.minPriceCents == minPriceCents &&
      other.maxPriceCents == maxPriceCents;

  @override
  int get hashCode => Object.hash(interval, direction, metric, minPriceCents, maxPriceCents);
}

class TrendRow {
  const TrendRow({
    required this.oracleId,
    required this.printingId,
    required this.name,
    required this.nameIt,
    required this.scryfallUuid,
    required this.setCode,
    required this.currentCents,
    required this.pastCents,
  });

  final int oracleId;
  final int printingId;
  final String name;
  final String? nameIt;
  final String scryfallUuid;
  final String setCode;
  final int currentCents;
  final int pastCents;

  int get deltaCents => currentCents - pastCents;
  double get deltaPercent => pastCents == 0 ? 0 : deltaCents / pastCents * 100;

  String displayName({required bool italian}) => italian ? (nameIt ?? name) : name;
}

extension TrendQueries on CatalogDatabase {
  /// Carte con la variazione di prezzo maggiore (rialzi o ribassi) nell'intervallo scelto,
  /// nella fascia di prezzo indicata. Una sola stampa per carta (quella che si muove di più).
  Future<List<TrendRow>> priceMovers(TrendQuery q, {int limit = 100}) async {
    final past = 'tr.${q.interval.column}';
    final delta = '(p.price_eur_cents - $past)';
    final ratio = '(CAST($delta AS REAL) / $past)';
    final key = switch (q.metric) {
      TrendMetric.percent => ratio,
      TrendMetric.absolute => delta,
      TrendMetric.relevance => '($delta * MIN(ABS($ratio), 1.0))',
    };
    final winners = q.direction == TrendDirection.winners;
    final max = q.maxPriceCents;
    // Con un solo MAX()/MIN() SQLite prende le altre colonne dalla riga che lo realizza.
    final rows = await customSelect(
      'SELECT o.id AS oracle_id, p.id AS printing_id, o.name, t.name AS name_it, p.scryfall_uuid, '
      'p.set_code, p.price_eur_cents AS current, $past AS past, ${winners ? 'MAX' : 'MIN'}($key) AS score '
      'FROM price_trends tr JOIN printings p ON p.id = tr.printing_id '
      'JOIN oracle_cards o ON o.id = p.oracle_id '
      "LEFT JOIN card_translations t ON t.oracle_id = o.id AND t.lang = 'it' "
      'WHERE $past IS NOT NULL AND $past > 0 AND p.price_eur_cents >= ? '
      '${max == null ? '' : 'AND p.price_eur_cents <= ? '}'
      'AND $delta ${winners ? '>' : '<'} 0 '
      'GROUP BY o.id ORDER BY score ${winners ? 'DESC' : 'ASC'} LIMIT ?',
      variables: [
        Variable.withInt(q.minPriceCents),
        if (max != null) Variable.withInt(max),
        Variable.withInt(limit),
      ],
      readsFrom: {priceTrends, printings, oracleCards},
    ).get();
    return [
      for (final r in rows)
        TrendRow(
          oracleId: r.read<int>('oracle_id'),
          printingId: r.read<int>('printing_id'),
          name: r.read<String>('name'),
          nameIt: r.readNullable<String>('name_it'),
          scryfallUuid: r.read<String>('scryfall_uuid'),
          setCode: r.read<String>('set_code'),
          currentCents: r.read<int>('current'),
          pastCents: r.read<int>('past'),
        ),
    ];
  }

  /// true se il catalogo contiene già dati di storico (servono almeno 2 giorni di pipeline).
  Future<bool> hasTrendData() async =>
      (await customSelect('SELECT EXISTS(SELECT 1 FROM price_trends) AS e').getSingle()).read<bool>('e');
}
