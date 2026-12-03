import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/database/catalog/catalog_lookup.dart';
import '../../core/database/user/user_database.dart';
import '../../core/providers.dart';

// Provider scritti a mano (non generati): il generatore di Riverpod non risolve i tipi
// prodotti da Drift nello stesso passaggio di build.

/// Riga di una lista con i dati di catalogo della stampa (null se non più presente).
class CollectionEntry {
  const CollectionEntry(this.item, this.card);
  final ListItem item;
  final CatalogCard? card;

  int? get unitPriceCents => card?.priceFor(item.finish);
  int get totalCents => (unitPriceCents ?? 0) * item.quantity;
}

class ListSummary {
  const ListSummary({this.cards = 0, this.unique = 0, this.valueCents = 0});
  final int cards;
  final int unique;
  final int valueCents;

  static const empty = ListSummary();
}

final listItemsStreamProvider = StreamProvider.autoDispose.family<List<ListItem>, int>(
  (ref, listId) => ref.watch(userDatabaseProvider).watchListItems(listId),
);

final listProvider = StreamProvider.autoDispose.family<UserList?, int>(
  (ref, listId) => ref.watch(userDatabaseProvider).watchLists().map(
        (lists) => lists.where((l) => l.id == listId).firstOrNull,
      ),
);

Future<Map<String, CatalogCard>> _lookup(Ref ref, Iterable<String> uuids) async {
  final handle = await ref.watch(catalogProvider.future);
  return handle == null ? const {} : handle.db.cardsByUuid(uuids);
}

final listEntriesProvider = FutureProvider.autoDispose.family<List<CollectionEntry>, int>((ref, listId) async {
  final items = await ref.watch(listItemsStreamProvider(listId).future);
  final cards = await _lookup(ref, items.map((i) => i.scryfallUuid));
  return [for (final i in items) CollectionEntry(i, cards[i.scryfallUuid])];
});

final _allItemsProvider = StreamProvider.autoDispose<List<ListItem>>(
  (ref) => ref.watch(userDatabaseProvider).watchAllListItems(),
);

/// Carte, carte uniche e valore per ogni lista.
final listSummariesProvider = FutureProvider.autoDispose<Map<int, ListSummary>>((ref) async {
  final items = await ref.watch(_allItemsProvider.future);
  final cards = await _lookup(ref, items.map((i) => i.scryfallUuid));
  final byList = <int, List<ListItem>>{};
  for (final i in items) {
    (byList[i.listId] ??= []).add(i);
  }
  return {
    for (final MapEntry(key: listId, value: rows) in byList.entries)
      listId: ListSummary(
        cards: rows.fold(0, (sum, i) => sum + i.quantity),
        unique: rows.map((i) => i.oracleUuid).toSet().length,
        valueCents: rows.fold(0, (sum, i) => sum + (cards[i.scryfallUuid]?.priceFor(i.finish) ?? 0) * i.quantity),
      ),
  };
});
