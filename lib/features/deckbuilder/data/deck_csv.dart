import '../../../core/database/user/user_database.dart';
import '../../../core/services/csv.dart';
import 'deck_analysis.dart';

/// Sezione del mazzo da una colonna Board/Section di Moxfield, ManaBox, Archidekt…
/// (vuota = mazzo principale).
DeckBoard parseDeckBoard(String? value) {
  final v = (value ?? '').trim().toLowerCase();
  if (v.startsWith('command')) return DeckBoard.commander;
  if (v.startsWith('side')) return DeckBoard.sideboard;
  if (v.startsWith('maybe') || v.startsWith('consider') || v == 'forse') return DeckBoard.maybeboard;
  return DeckBoard.main;
}

const _boardLabels = {
  DeckBoard.main: 'mainboard',
  DeckBoard.sideboard: 'sideboard',
  DeckBoard.maybeboard: 'maybeboard',
  DeckBoard.commander: 'commander',
};

/// Esporta il mazzo in CSV: colonne in stile Moxfield più Board, Tags e Scryfall ID (ManaBox).
/// Si reimporta con l'import CSV dei mazzi senza perdere sezioni né tag.
String exportDeckCsv(List<DeckEntry> entries) => toCsv([
      ['Count', 'Name', 'Edition', 'Collector Number', 'Foil', 'Board', 'Tags', 'Scryfall ID'],
      for (final e in entries)
        [
          e.row.quantity,
          e.card?.name ?? '',
          e.row.setCode,
          e.row.collectorNumber,
          switch (e.row.finish) {
            CardFinish.foil => 'foil',
            CardFinish.etched => 'etched',
            CardFinish.nonfoil => '',
          },
          _boardLabels[e.row.board],
          e.row.tags.join(', '),
          e.row.scryfallUuid,
        ],
    ]);
