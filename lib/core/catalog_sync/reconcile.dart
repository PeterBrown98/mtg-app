import 'package:drift/drift.dart';

import '../database/catalog/catalog_database.dart';
import '../database/catalog/catalog_lookup.dart';
import '../database/user/user_database.dart';

/// Dopo l'installazione di un nuovo catalogo verifica che ogni carta salvata dall'utente esista
/// ancora. Se Scryfall ha cambiato l'ID di una stampa, la ritrova per set e numero; altrimenti
/// la marca come "orfana" senza mai eliminarla. Ritorna il numero di righe orfane.
Future<int> reconcileUserData(UserDatabase user, CatalogDatabase catalog) async {
  final refs = <String, (String, String)>{};
  for (final i in await user.select(user.listItems).get()) {
    refs[i.scryfallUuid] = (i.setCode, i.collectorNumber);
  }
  for (final c in await user.select(user.deckCards).get()) {
    refs[c.scryfallUuid] = (c.setCode, c.collectorNumber);
  }
  if (refs.isEmpty) return 0;

  final found = await catalog.cardsByUuid(refs.keys);
  var orphans = 0;
  await user.transaction(() async {
    for (final MapEntry(key: uuid, value: (set, number)) in refs.entries) {
      if (found.containsKey(uuid)) {
        await _update(
          user,
          uuid,
          const ListItemsCompanion(isOrphan: Value(false)),
          const DeckCardsCompanion(isOrphan: Value(false)),
        );
        continue;
      }
      final replacement = await catalog.cardBySetNumber(set, number);
      // Se il nuovo ID collide con una riga già presente (vincolo di unicità), la riga resta
      // com'è e viene marcata orfana: meglio un avviso che perdere dati.
      var replaced = false;
      if (replacement != null) {
        try {
          await _update(
            user,
            uuid,
            ListItemsCompanion(
              scryfallUuid: Value(replacement.scryfallUuid),
              oracleUuid: Value(replacement.oracleUuid),
              isOrphan: const Value(false),
            ),
            DeckCardsCompanion(
              scryfallUuid: Value(replacement.scryfallUuid),
              oracleUuid: Value(replacement.oracleUuid),
              isOrphan: const Value(false),
            ),
          );
          replaced = true;
        } on Exception {
          replaced = false;
        }
      }
      if (!replaced) {
        orphans++;
        await _update(
          user,
          uuid,
          const ListItemsCompanion(isOrphan: Value(true)),
          const DeckCardsCompanion(isOrphan: Value(true)),
        );
      }
    }
  });
  return orphans;
}

Future<void> _update(UserDatabase user, String uuid, ListItemsCompanion item, DeckCardsCompanion card) async {
  await (user.update(user.listItems)..where((i) => i.scryfallUuid.equals(uuid))).write(item);
  await (user.update(user.deckCards)..where((c) => c.scryfallUuid.equals(uuid))).write(card);
}
