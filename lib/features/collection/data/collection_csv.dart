import '../../../core/database/user/user_database.dart';
import '../../../core/services/csv.dart';
import '../collection_providers.dart';

/// Riga letta da un CSV di collezione (Moxfield, ManaBox o simili).
class CsvCardRow {
  const CsvCardRow({
    required this.quantity,
    required this.name,
    this.setCode,
    this.collectorNumber,
    this.scryfallId,
    this.finish = CardFinish.nonfoil,
    this.condition = CardCondition.nm,
    this.language = 'en',
    this.board,
    this.tags = const [],
  });

  final int quantity;
  final String name;
  final String? setCode;
  final String? collectorNumber;
  final String? scryfallId;
  final CardFinish finish;
  final CardCondition condition;
  final String language;

  /// Solo per i mazzi: sezione (colonna Board/Section) e tag (colonna Tags/Category).
  final String? board;
  final List<String> tags;
}

const _languageNames = {
  'english': 'en', 'italian': 'it', 'german': 'de', 'french': 'fr', 'spanish': 'es',
  'portuguese': 'pt', 'japanese': 'ja', 'korean': 'ko', 'russian': 'ru',
  'chinese simplified': 'zhs', 'simplified chinese': 'zhs', 'chinese traditional': 'zht', 'traditional chinese': 'zht',
};

const _languageLabels = {
  'en': 'English', 'it': 'Italian', 'de': 'German', 'fr': 'French', 'es': 'Spanish', 'pt': 'Portuguese',
  'ja': 'Japanese', 'ko': 'Korean', 'ru': 'Russian', 'zhs': 'Chinese Simplified', 'zht': 'Chinese Traditional',
};

CardCondition _parseCondition(String value) {
  final v = value.trim().toLowerCase().replaceAll('_', ' ');
  return switch (v) {
    'nm' || 'near mint' || 'mint' || 'm' => CardCondition.nm,
    'ex' || 'excellent' || 'lightly played' || 'slightly played' || 'sp' => CardCondition.ex,
    'gd' || 'good' || 'moderately played' || 'mp' => CardCondition.gd,
    'lp' || 'light played' => CardCondition.lp,
    'pl' || 'played' || 'heavily played' || 'hp' => CardCondition.pl,
    'po' || 'poor' || 'damaged' || 'dmg' => CardCondition.po,
    _ => CardCondition.nm,
  };
}

const _conditionLabels = {
  CardCondition.nm: 'Near Mint',
  CardCondition.ex: 'Lightly Played',
  CardCondition.gd: 'Moderately Played',
  CardCondition.lp: 'Moderately Played',
  CardCondition.pl: 'Heavily Played',
  CardCondition.po: 'Damaged',
};

CardFinish _parseFinish(String value) {
  final v = value.trim().toLowerCase();
  if (v.contains('etched')) return CardFinish.etched;
  if (v == 'foil' || v == 'true' || v == 'yes' || v == '1') return CardFinish.foil;
  return CardFinish.nonfoil;
}

/// Interpreta un CSV con intestazione. Colonne riconosciute (maiuscole indifferenti):
/// Count/Quantity, Name, Edition/Set code, Collector Number, Scryfall ID, Foil, Condition, Language.
({List<CsvCardRow> rows, int skipped}) parseCollectionCsv(String text) {
  final table = parseCsv(text);
  if (table.isEmpty) return (rows: const [], skipped: 0);
  final header = [for (final h in table.first) h.trim().toLowerCase()];
  int? col(List<String> names) {
    for (final n in names) {
      final i = header.indexOf(n);
      if (i >= 0) return i;
    }
    return null;
  }

  final qty = col(['count', 'quantity', 'qty', 'amount']);
  final name = col(['name', 'card name', 'card']);
  final set = col(['edition', 'set code', 'set', 'setcode']);
  final number = col(['collector number', 'card number', 'number', 'collector_number']);
  final scryfall = col(['scryfall id', 'scryfall_id', 'scryfallid']);
  final foil = col(['foil', 'printing', 'finish']);
  final condition = col(['condition']);
  final language = col(['language', 'lang']);
  final board = col(['board', 'section', 'zone']);
  final tags = col(['tags', 'tag', 'category', 'categories']);

  String? cell(List<String> row, int? i) {
    if (i == null || i >= row.length) return null;
    final v = row[i].trim();
    return v.isEmpty ? null : v;
  }

  final rows = <CsvCardRow>[];
  var skipped = 0;
  for (final r in table.skip(1)) {
    final cardName = cell(r, name);
    final id = cell(r, scryfall);
    if (cardName == null && id == null) {
      skipped++;
      continue;
    }
    final langValue = cell(r, language)?.toLowerCase();
    rows.add(CsvCardRow(
      quantity: int.tryParse(cell(r, qty) ?? '') ?? 1,
      name: cardName ?? '',
      setCode: cell(r, set)?.toLowerCase(),
      collectorNumber: cell(r, number),
      scryfallId: id,
      finish: _parseFinish(cell(r, foil) ?? ''),
      condition: _parseCondition(cell(r, condition) ?? ''),
      language: langValue == null ? 'en' : (_languageNames[langValue] ?? langValue),
      board: cell(r, board),
      tags: [
        for (final t in (cell(r, tags) ?? '').split(RegExp(r'[,;|]')))
          if (t.trim().isNotEmpty) t.trim(),
      ],
    ));
  }
  return (rows: rows, skipped: skipped);
}

/// Esporta una lista in CSV compatibile con Moxfield (con in più la colonna Scryfall ID, usata da ManaBox).
String exportCollectionCsv(List<CollectionEntry> entries) => toCsv([
      ['Count', 'Name', 'Edition', 'Condition', 'Language', 'Foil', 'Collector Number', 'Scryfall ID'],
      for (final e in entries)
        [
          e.item.quantity,
          e.card?.name ?? '',
          e.item.setCode,
          _conditionLabels[e.item.condition],
          _languageLabels[e.item.language] ?? e.item.language,
          switch (e.item.finish) {
            CardFinish.foil => 'foil',
            CardFinish.etched => 'etched',
            CardFinish.nonfoil => '',
          },
          e.item.collectorNumber,
          e.item.scryfallUuid,
        ],
    ]);
