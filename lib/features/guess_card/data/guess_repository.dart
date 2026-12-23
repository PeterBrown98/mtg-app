import 'dart:math';

import 'package:drift/drift.dart';

import '../../../core/database/catalog/catalog_constants.dart';
import '../../../core/database/catalog/catalog_database.dart';
import '../../cards_search/data/search_query.dart';
import 'guess_logic.dart';

/// Formati cartacei: una carta legale in almeno uno di questi è una carta "vera"
/// (esclude pedine, carte digitali di Alchemy e carte non ufficiali).
const _paperFormats = [
  'standard', 'pioneer', 'modern', 'legacy', 'vintage', 'commander', 'pauper', 'oathbreaker', 'duel', 'premodern',
  'paupercommander', 'predh',
];

int get _paperMask => _paperFormats.fold(0, (m, f) => m | formatBit(f));

const _firstRelease = '(SELECT MIN(pr.released_at) FROM printings pr WHERE pr.oracle_id = o.id)';

/// Query del minigioco sul catalogo.
class GuessRepository {
  GuessRepository(this._db, {Random? random}) : _random = random ?? Random();

  final CatalogDatabase _db;
  final Random _random;

  /// Carte da cui si pesca con le impostazioni date: prima filtrate, poi le N più giocate.
  Future<List<int>> poolIds(GuessSettings s) async {
    final where = <String>['(o.legal_mask & ?) != 0'];
    final vars = <Variable>[Variable.withInt(_paperMask)];

    if (s.format != null && kFormats.contains(s.format)) {
      where.add('(o.legal_mask & ?) != 0');
      vars.add(Variable.withInt(formatBit(s.format!)));
    }
    // Colori: "al massimo" quelli scelti; incolore a parte.
    final colorMask = s.colors & 31;
    final colorless = (s.colors & GuessSettings.kColorless) != 0;
    if (s.colors != GuessSettings.kAllColorsFilter) {
      where.add('((o.colors = 0 AND ?) OR (o.colors != 0 AND (o.colors & ?) = 0))');
      vars
        ..add(Variable.withBool(colorless))
        ..add(Variable.withInt(~colorMask & 31));
    }
    if (s.types != 0) {
      final any = [
        for (final t in CardType.values)
          if ((s.types & t.bit) != 0) t,
      ];
      where.add('(${any.map((_) => "o.type_line LIKE ?").join(' OR ')})');
      vars.addAll(any.map((t) => Variable.withString('%${t.typeLine}%')));
    }
    if (s.minYear != null) {
      where.add('$_firstRelease >= ?');
      vars.add(Variable.withString('${s.minYear}'));
    }
    if (s.maxYear != null) {
      where.add('$_firstRelease < ?');
      vars.add(Variable.withString('${s.maxYear! + 1}'));
    }

    final limit = s.poolSize == null ? '' : ' LIMIT ?';
    if (s.poolSize != null) vars.add(Variable.withInt(s.poolSize!));
    final rows = await _db.customSelect(
      'SELECT o.id FROM oracle_cards o WHERE ${where.join(' AND ')} '
      'ORDER BY o.edhrec_rank IS NULL, o.edhrec_rank, o.id$limit',
      variables: vars,
    ).get();
    return [for (final r in rows) r.read<int>('id')];
  }

  /// Pesca a caso una carta del gruppo; null se il gruppo è vuoto.
  Future<GuessCard?> randomCard(GuessSettings s, {int? avoid}) async {
    final ids = await poolIds(s);
    if (ids.isEmpty) return null;
    var id = ids[_random.nextInt(ids.length)];
    if (id == avoid && ids.length > 1) id = ids[(ids.indexOf(id) + 1 + _random.nextInt(ids.length - 1)) % ids.length];
    return (await cards([id]))[id];
  }

  /// Carte con le caratteristiche del gioco, per id della carta logica.
  Future<Map<int, GuessCard>> cards(Iterable<int> ids) async {
    final list = ids.toSet().toList();
    if (list.isEmpty) return const {};
    final rows = await _db.customSelect(
      'SELECT o.id, o.name, t.name AS name_it, o.mana_cost, o.cmc, o.type_line, t.type_line AS type_line_it, '
      "COALESCE(o.oracle_text, (SELECT group_concat(f.oracle_text, char(10) || '//' || char(10)) "
      'FROM card_faces f WHERE f.oracle_id = o.id)) AS text, t.text AS text_it, '
      "(SELECT group_concat(f.name, '|') FROM card_faces f WHERE f.oracle_id = o.id) AS face_names, "
      'o.power, o.toughness, o.colors, o.edhrec_rank, p.rarity, p.scryfall_uuid, p.id AS printing_id, '
      '$_firstRelease AS first_release '
      "FROM oracle_cards o LEFT JOIN card_translations t ON t.oracle_id = o.id AND t.lang = 'it' "
      'LEFT JOIN printings p ON p.id = o.default_printing_id '
      'WHERE o.id IN (${list.map((_) => '?').join(',')})',
      variables: [for (final id in list) Variable.withInt(id)],
    ).get();
    return {
      for (final r in rows)
        r.read<int>('id'): GuessCard(
          oracleId: r.read<int>('id'),
          name: r.read<String>('name'),
          nameIt: r.readNullable<String>('name_it'),
          faceNames: (r.readNullable<String>('face_names') ?? '').split('|').where((n) => n.isNotEmpty).toList(),
          manaCost: r.readNullable<String>('mana_cost'),
          manaValue: r.read<double>('cmc'),
          typeLine: r.read<String>('type_line'),
          typeLineIt: r.readNullable<String>('type_line_it'),
          text: r.readNullable<String>('text'),
          textIt: r.readNullable<String>('text_it'),
          power: r.readNullable<String>('power'),
          toughness: r.readNullable<String>('toughness'),
          colors: r.read<int>('colors'),
          edhrecRank: r.readNullable<int>('edhrec_rank'),
          rarity: r.readNullable<String>('rarity'),
          firstYear: int.tryParse((r.readNullable<String>('first_release') ?? '').split('-').first),
          scryfallUuid: r.readNullable<String>('scryfall_uuid'),
          printingId: r.readNullable<int>('printing_id'),
        ),
    };
  }
}
