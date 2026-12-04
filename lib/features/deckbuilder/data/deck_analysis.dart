import '../../../core/database/catalog/catalog_constants.dart';
import '../../../core/database/catalog/catalog_lookup.dart';
import '../../../core/database/user/deck_formats.dart';
import '../../../core/database/user/user_database.dart';
import '../../../shared/widgets/mana_symbols.dart';

/// Possesso di una riga del mazzo rispetto alla collezione.
enum Ownership {
  /// Hai abbastanza copie di questa stampa.
  exact,

  /// Hai abbastanza copie della carta, ma (anche) di altre edizioni.
  otherPrinting,

  /// Ne mancano almeno una.
  missing,
}

/// Copie possedute nella collezione, per stampa e per carta logica.
class CollectionCounts {
  const CollectionCounts({this.byPrinting = const {}, this.byOracle = const {}});
  final Map<String, int> byPrinting;
  final Map<String, int> byOracle;

  static const empty = CollectionCounts();
}

class DeckEntry {
  const DeckEntry({
    required this.row,
    required this.card,
    required this.ownership,
    required this.missing,
    required this.missingCostCents,
  });

  final DeckCard row;
  final CatalogCard? card;
  final Ownership ownership;

  /// Copie mancanti per completare questa riga.
  final int missing;
  final int missingCostCents;

  int get quantity => row.quantity;
  int get totalCents => (card?.priceFor(row.finish) ?? 0) * row.quantity;
}

enum DeckIssueKind {
  /// Numero di carte diverso da quello richiesto (detail = trovate, expected = richieste).
  deckSize,
  sideboardTooBig,
  noCommander,
  tooManyCopies,
  notLegal,
  outsideIdentity,
}

class DeckIssue {
  const DeckIssue(this.kind, {this.cardName, this.oracleUuid, this.count, this.expected});
  final DeckIssueKind kind;

  /// Carta interessata (per evidenziarne le righe), se il problema riguarda una carta.
  final String? oracleUuid;
  final String? cardName;
  final int? count;
  final int? expected;
}

class DeckAnalysis {
  const DeckAnalysis({
    required this.entries,
    required this.boardCounts,
    required this.valueCents,
    required this.missingCards,
    required this.missingCostCents,
    required this.ownershipCounts,
    required this.curve,
    required this.pips,
    required this.landSources,
    required this.averageCmc,
    required this.issues,
  });

  final List<DeckEntry> entries;
  final Map<DeckBoard, int> boardCounts;

  /// Valore di comandante + main (sideboard e forse esclusi).
  final int valueCents;
  final int missingCards;
  final int missingCostCents;

  /// Righe (comandante + main) per stato di possesso.
  final Map<Ownership, int> ownershipCounts;

  /// Curva di mana delle non-terre: indice = valore di mana, l'ultimo raccoglie 7+.
  final List<int> curve;

  /// Simboli di mana colorati nei costi (non-terre) e fonti tra le terre, per colore.
  final Map<MtgColor, int> pips;
  final Map<MtgColor, int> landSources;
  final double averageCmc;
  final List<DeckIssue> issues;

  /// Problemi che riguardano una specifica carta.
  List<DeckIssue> issuesFor(String oracleUuid) => [for (final i in issues) if (i.oracleUuid == oracleUuid) i];

  int get playableCount => (boardCounts[DeckBoard.main] ?? 0) + (boardCounts[DeckBoard.commander] ?? 0);
}

const int kCurveBuckets = 8; // 0..6 e 7+

/// Carte richieste nei formati con comandante.
int? commanderDeckSize(String format) => switch (format) {
      'commander' || 'paupercommander' || 'brawl' => 100,
      'oathbreaker' => 60,
      _ => null,
    };

DeckAnalysis analyzeDeck({
  required String format,
  required List<DeckCard> rows,
  required Map<String, CatalogCard> cards,
  required CollectionCounts collection,
  required Map<String, int?> minPriceByOracle,
}) {
  // Il possesso si calcola per carta logica sommando le righe giocabili, così due stampe
  // diverse della stessa carta nel mazzo non contano due volte le stesse copie possedute.
  final neededByOracle = <String, int>{};
  for (final r in rows.where((r) => r.board != DeckBoard.maybeboard)) {
    neededByOracle[r.oracleUuid] = (neededByOracle[r.oracleUuid] ?? 0) + r.quantity;
  }

  final entries = <DeckEntry>[];
  for (final r in rows) {
    final exact = collection.byPrinting[r.scryfallUuid] ?? 0;
    final anyPrinting = collection.byOracle[r.oracleUuid] ?? 0;
    final needed = r.board == DeckBoard.maybeboard ? r.quantity : (neededByOracle[r.oracleUuid] ?? r.quantity);
    final ownership = exact >= r.quantity
        ? Ownership.exact
        : anyPrinting >= needed
            ? Ownership.otherPrinting
            : Ownership.missing;
    // Le copie mancanti si attribuiscono proporzionalmente alla riga.
    final missingForOracle = (needed - anyPrinting).clamp(0, needed);
    final missing = ownership == Ownership.missing
        ? (missingForOracle * r.quantity / needed).ceil().clamp(1, r.quantity)
        : 0;
    final unitPrice = minPriceByOracle[r.oracleUuid] ?? cards[r.scryfallUuid]?.priceFor(r.finish) ?? 0;
    entries.add(DeckEntry(
      row: r,
      card: cards[r.scryfallUuid],
      ownership: ownership,
      missing: missing,
      missingCostCents: missing * unitPrice,
    ));
  }

  final boardCounts = {for (final b in DeckBoard.values) b: 0};
  for (final e in entries) {
    boardCounts[e.row.board] = boardCounts[e.row.board]! + e.quantity;
  }

  final playable = entries.where((e) => e.row.board == DeckBoard.main || e.row.board == DeckBoard.commander);
  final ownershipCounts = {for (final o in Ownership.values) o: 0};
  var missingCards = 0;
  var missingCost = 0;
  for (final e in playable) {
    ownershipCounts[e.ownership] = ownershipCounts[e.ownership]! + 1;
    missingCards += e.missing;
    missingCost += e.missingCostCents;
  }

  final curve = List.filled(kCurveBuckets, 0);
  final pips = {for (final c in MtgColor.values) c: 0};
  final sources = {for (final c in MtgColor.values) c: 0};
  var cmcSum = 0.0;
  var nonLand = 0;
  for (final e in playable) {
    final card = e.card;
    if (card == null) continue;
    if (card.isLand) {
      for (final c in MtgColor.values) {
        if (card.colorIdentity & c.bit != 0) sources[c] = sources[c]! + e.quantity;
      }
      continue;
    }
    curve[card.cmc.floor().clamp(0, kCurveBuckets - 1)] += e.quantity;
    cmcSum += card.cmc * e.quantity;
    nonLand += e.quantity;
    for (final symbol in parseManaSymbols(card.manaCost)) {
      for (final c in MtgColor.values) {
        if (symbol.split('/').contains(c.symbol)) pips[c] = pips[c]! + e.quantity;
      }
    }
  }

  // Valore del mazzo giocabile: comandante + main (sideboard e forse esclusi).
  final value = playable.fold(0, (sum, e) => sum + e.totalCents);

  return DeckAnalysis(
    entries: entries,
    boardCounts: boardCounts,
    valueCents: value,
    missingCards: missingCards,
    missingCostCents: missingCost,
    ownershipCounts: ownershipCounts,
    curve: curve,
    pips: pips,
    landSources: sources,
    averageCmc: nonLand == 0 ? 0 : cmcSum / nonLand,
    issues: validateDeck(format, entries, boardCounts),
  );
}

/// Controlla le regole principali del formato.
List<DeckIssue> validateDeck(String format, List<DeckEntry> entries, Map<DeckBoard, int> boardCounts) {
  if (format == kCasualFormat) return const [];
  final issues = <DeckIssue>[];
  final commanderSize = commanderDeckSize(format);
  final bit = kFormats.contains(format) ? formatBit(format) : 0;
  final main = boardCounts[DeckBoard.main] ?? 0;
  final commanders = entries.where((e) => e.row.board == DeckBoard.commander).toList();

  // Copie per carta logica (main + comandante + sideboard).
  final copies = <String, (int, DeckEntry)>{};
  for (final e in entries.where((e) => e.row.board != DeckBoard.maybeboard)) {
    final c = copies[e.row.oracleUuid];
    copies[e.row.oracleUuid] = ((c?.$1 ?? 0) + e.quantity, c?.$2 ?? e);
  }

  if (commanderSize != null) {
    final total = main + (boardCounts[DeckBoard.commander] ?? 0);
    if (commanders.isEmpty) issues.add(const DeckIssue(DeckIssueKind.noCommander));
    if (total != commanderSize) {
      issues.add(DeckIssue(DeckIssueKind.deckSize, count: total, expected: commanderSize));
    }
    final identity = commanders.fold(0, (mask, e) => mask | (e.card?.colorIdentity ?? 0));
    for (final e in entries.where((e) => e.row.board == DeckBoard.main)) {
      final card = e.card;
      if (commanders.isNotEmpty && card != null && card.colorIdentity & ~identity != 0) {
        issues.add(DeckIssue(DeckIssueKind.outsideIdentity, cardName: card.name, oracleUuid: card.oracleUuid));
      }
    }
  } else {
    if (main < 60) issues.add(DeckIssue(DeckIssueKind.deckSize, count: main, expected: 60));
    final side = boardCounts[DeckBoard.sideboard] ?? 0;
    if (side > 15) issues.add(DeckIssue(DeckIssueKind.sideboardTooBig, count: side, expected: 15));
  }

  final maxCopies = commanderSize != null ? 1 : 4;
  for (final (count, entry) in copies.values) {
    final card = entry.card;
    if (card == null) continue;
    if (!card.unlimitedCopies && count > maxCopies) {
      issues.add(DeckIssue(DeckIssueKind.tooManyCopies,
          cardName: card.name, oracleUuid: card.oracleUuid, count: count, expected: maxCopies));
    }
    if (bit != 0 && card.legalMask & bit == 0) {
      issues.add(DeckIssue(DeckIssueKind.notLegal, cardName: card.name, oracleUuid: card.oracleUuid));
    }
  }
  return issues;
}
