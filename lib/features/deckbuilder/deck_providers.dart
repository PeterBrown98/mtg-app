import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/database/catalog/catalog_lookup.dart';
import '../../core/database/user/user_database.dart';
import '../../core/providers.dart';
import 'data/deck_analysis.dart';

// Provider scritti a mano: il generatore non risolve i tipi generati da Drift.

final deckProvider = StreamProvider.autoDispose.family<Deck, int>(
  (ref, deckId) => ref.watch(userDatabaseProvider).watchDeck(deckId),
);

final deckCardsProvider = StreamProvider.autoDispose.family<List<DeckCard>, int>(
  (ref, deckId) => ref.watch(userDatabaseProvider).watchDeckCards(deckId),
);

final collectionCountsProvider = StreamProvider.autoDispose<CollectionCounts>((ref) {
  return ref.watch(userDatabaseProvider).watchCollectionCounts().map((rows) {
    final byPrinting = <String, int>{};
    final byOracle = <String, int>{};
    for (final (printing, oracle, quantity) in rows) {
      byPrinting[printing] = (byPrinting[printing] ?? 0) + quantity;
      byOracle[oracle] = (byOracle[oracle] ?? 0) + quantity;
    }
    return CollectionCounts(byPrinting: byPrinting, byOracle: byOracle);
  });
});

final deckAnalysisProvider = FutureProvider.autoDispose.family<DeckAnalysis, int>((ref, deckId) async {
  final deck = await ref.watch(deckProvider(deckId).future);
  final rows = await ref.watch(deckCardsProvider(deckId).future);
  final collection = await ref.watch(collectionCountsProvider.future);
  final handle = await ref.watch(catalogProvider.future);
  final cards = handle == null ? <String, CatalogCard>{} : await handle.db.cardsByUuid(rows.map((r) => r.scryfallUuid));
  final minPrices =
      handle == null ? <String, int?>{} : await handle.db.minPriceByOracle(rows.map((r) => r.oracleUuid));
  return analyzeDeck(
    format: deck.format,
    rows: rows,
    cards: cards,
    collection: collection,
    minPriceByOracle: minPrices,
  );
});

/// Riepilogo di un mazzo per l'elenco: carte giocabili, valore e immagine di copertina.
class DeckSummary {
  const DeckSummary({required this.cards, required this.valueCents, this.coverUuid});
  final int cards;
  final int valueCents;
  final String? coverUuid;

  static const empty = DeckSummary(cards: 0, valueCents: 0);
}

final _allDeckCardsProvider = StreamProvider.autoDispose<List<DeckCard>>(
  (ref) => ref.watch(userDatabaseProvider).watchAllDeckCards(),
);

final deckSummariesProvider = FutureProvider.autoDispose<Map<int, DeckSummary>>((ref) async {
  final rows = await ref.watch(_allDeckCardsProvider.future);
  final handle = await ref.watch(catalogProvider.future);
  final cards = handle == null ? <String, CatalogCard>{} : await handle.db.cardsByUuid(rows.map((r) => r.scryfallUuid));

  final byDeck = <int, List<DeckCard>>{};
  for (final r in rows) {
    (byDeck[r.deckId] ??= []).add(r);
  }
  return {
    for (final MapEntry(key: deckId, value: deckRows) in byDeck.entries)
      deckId: () {
        final playable = deckRows.where((r) => r.board == DeckBoard.main || r.board == DeckBoard.commander);
        final commander = deckRows.where((r) => r.board == DeckBoard.commander).firstOrNull;
        // Copertina: il comandante, altrimenti la carta più costosa.
        final priciest = ([...playable]..sort((a, b) => (cards[b.scryfallUuid]?.priceFor(b.finish) ?? 0)
                .compareTo(cards[a.scryfallUuid]?.priceFor(a.finish) ?? 0)))
            .firstOrNull;
        return DeckSummary(
          cards: playable.fold(0, (sum, r) => sum + r.quantity),
          valueCents: playable.fold(0, (sum, r) => sum + (cards[r.scryfallUuid]?.priceFor(r.finish) ?? 0) * r.quantity),
          coverUuid: (commander ?? priciest)?.scryfallUuid,
        );
      }(),
  };
});

/// Elenco dei tag proposti, comune a tutti i mazzi.
final deckTagsProvider = StreamProvider.autoDispose<List<DeckTag>>(
  (ref) => ref.watch(userDatabaseProvider).watchDeckTags(),
);

/// Visualizzazione delle carte del mazzo: lista compatta o griglia di immagini.
final deckGridViewProvider = NotifierProvider<DeckGridView, bool>(DeckGridView.new);

/// Colonne dell'elenco di mazzi e cartelle: 1 = una riga ciascuno, 2 o 3 = tabella.
final deckListColumnsProvider = NotifierProvider<DeckListColumns, int>(DeckListColumns.new);

class DeckListColumns extends Notifier<int> {
  static const _key = 'decks.columns';

  @override
  int build() => (ref.watch(sharedPreferencesProvider).getInt(_key) ?? 1).clamp(1, 3);

  Future<void> set(int columns) async {
    state = columns.clamp(1, 3);
    await ref.read(sharedPreferencesProvider).setInt(_key, state);
  }
}

class DeckGridView extends Notifier<bool> {
  static const _key = 'deck.grid_view';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> toggle() async {
    state = !state;
    await ref.read(sharedPreferencesProvider).setBool(_key, state);
  }
}
