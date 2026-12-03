import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/user/user_providers.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../../shared/widgets/user_dialogs.dart';

/// Collezione e liste (Fase 3). Per ora elenca le liste da user.db.
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lists = ref.watch(userListsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navCollection)),
      body: Column(
        children: [
          for (final list in lists)
            ListTile(
              leading: Icon(listIcon(list.kind)),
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
