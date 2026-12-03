import '../../../core/database/catalog/catalog_lookup.dart';
import '../../../core/database/user/user_database.dart';

/// Riga letta da una lista testuale ("1 Sol Ring (CMM) 410 *F*").
class DeckTextLine {
  const DeckTextLine({
    required this.quantity,
    required this.name,
    required this.board,
    this.setCode,
    this.collectorNumber,
    this.finish = CardFinish.nonfoil,
  });

  final int quantity;
  final String name;
  final DeckBoard board;
  final String? setCode;
  final String? collectorNumber;
  final CardFinish finish;
}

final _linePattern = RegExp(
  r'^(\d+)\s*x?\s+(.+?)(?:\s+\(([A-Za-z0-9]{2,6})\)(?:\s+([^\s*]+))?)?(?:\s+\*([FE])\*)?\s*$',
);

DeckBoard? _sectionHeader(String line) {
  final h = line.toLowerCase().replaceAll(RegExp(r'[:/]'), '').trim();
  return switch (h) {
    'commander' || 'comandante' || 'commanders' => DeckBoard.commander,
    'deck' || 'main' || 'mainboard' || 'mazzo' => DeckBoard.main,
    'sideboard' || 'side' => DeckBoard.sideboard,
    'maybeboard' || 'maybe' || 'considering' => DeckBoard.maybeboard,
    _ => null,
  };
}

/// Interpreta una lista in formato testo (Moxfield/Arena/MTGO). Le intestazioni di sezione
/// (Commander, Deck, Sideboard, Maybeboard) cambiano il board; le righe non riconosciute
/// vengono ignorate e restituite in [unparsed].
({List<DeckTextLine> lines, List<String> unparsed}) parseDeckText(String text) {
  var board = DeckBoard.main;
  final lines = <DeckTextLine>[];
  final unparsed = <String>[];
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('//') || line.startsWith('#')) continue;
    final header = _sectionHeader(line);
    if (header != null) {
      board = header;
      continue;
    }
    // "SB: 2 Name" (formato MTGO)
    var body = line;
    var lineBoard = board;
    if (body.toUpperCase().startsWith('SB:')) {
      body = body.substring(3).trim();
      lineBoard = DeckBoard.sideboard;
    }
    final m = _linePattern.firstMatch(body);
    if (m == null) {
      unparsed.add(line);
      continue;
    }
    lines.add(DeckTextLine(
      quantity: int.parse(m.group(1)!),
      name: m.group(2)!.trim(),
      board: lineBoard,
      setCode: m.group(3)?.toLowerCase(),
      collectorNumber: m.group(4),
      finish: switch (m.group(5)) {
        'F' => CardFinish.foil,
        'E' => CardFinish.etched,
        _ => CardFinish.nonfoil,
      },
    ));
  }
  return (lines: lines, unparsed: unparsed);
}

/// Esporta il mazzo come testo: sezioni Commander / Deck / Sideboard / Maybeboard.
String exportDeckText(List<(DeckCard, CatalogCard?)> cards) {
  final buffer = StringBuffer();
  const sections = [
    (DeckBoard.commander, 'Commander'),
    (DeckBoard.main, 'Deck'),
    (DeckBoard.sideboard, 'Sideboard'),
    (DeckBoard.maybeboard, 'Maybeboard'),
  ];
  for (final (board, title) in sections) {
    final rows = cards.where((c) => c.$1.board == board).toList()
      ..sort((a, b) => (a.$2?.name ?? '').compareTo(b.$2?.name ?? ''));
    if (rows.isEmpty) continue;
    if (buffer.isNotEmpty) buffer.writeln();
    buffer.writeln(title);
    for (final (row, card) in rows) {
      final finish = switch (row.finish) {
        CardFinish.foil => ' *F*',
        CardFinish.etched => ' *E*',
        CardFinish.nonfoil => '',
      };
      buffer.writeln(
          '${row.quantity} ${card?.name ?? '?'} (${row.setCode.toUpperCase()}) ${row.collectorNumber}$finish');
    }
  }
  return buffer.toString().trimRight();
}
