import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/user/user_database.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../shared/widgets/placeholder_view.dart';

final _listsProvider = StreamProvider<List<UserList>>(
  (ref) => ref.watch(userDatabaseProvider).watchLists(),
);

/// Nome mostrato di una lista: localizzato per le liste di sistema.
String listDisplayName(BuildContext context, UserList list) {
  final l10n = context.l10n;
  return switch (list.kind) {
    ListKind.collection => l10n.listCollection,
    ListKind.wishlist => l10n.listWishlist,
    ListKind.trade => l10n.listTrade,
    ListKind.custom => list.name,
  };
}

/// Collezione e liste (Fase 3). Per ora elenca le liste di sistema da user.db.
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lists = ref.watch(_listsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navCollection)),
      body: Column(
        children: [
          for (final list in lists)
            ListTile(
              leading: Icon(switch (list.kind) {
                ListKind.collection => Icons.collections_bookmark_outlined,
                ListKind.wishlist => Icons.star_outline_rounded,
                ListKind.trade => Icons.swap_horiz_rounded,
                ListKind.custom => Icons.list_alt_rounded,
              }),
              title: Text(listDisplayName(context, list)),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          Expanded(
            child: PlaceholderView(icon: Icons.inventory_2_outlined, message: l10n.collectionComingSoon),
          ),
        ],
      ),
    );
  }
}
