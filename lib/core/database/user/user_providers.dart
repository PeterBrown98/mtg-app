import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers.dart';
import 'user_database.dart';

/// Liste dell'utente (di sistema + personalizzate), nell'ordine di visualizzazione.
final userListsProvider = StreamProvider<List<UserList>>(
  (ref) => ref.watch(userDatabaseProvider).watchLists(),
);

/// Mazzi dell'utente, dal modificato più di recente.
final decksProvider = StreamProvider<List<Deck>>(
  (ref) => ref.watch(userDatabaseProvider).watchDecks(),
);
