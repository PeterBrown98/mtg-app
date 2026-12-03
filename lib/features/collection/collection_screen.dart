import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/user/user_database.dart';
import '../../core/database/user/user_providers.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/user_dialogs.dart';
import 'collection_providers.dart';

/// Tab Collezione: valore della collezione e tutte le liste.
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  Future<void> _newList(BuildContext context, WidgetRef ref) async {
    final name = await showNewListDialog(context);
    if (name != null) await ref.read(userDatabaseProvider).createList(name);
  }

  Future<void> _listMenu(BuildContext context, WidgetRef ref, UserList list) async {
    if (list.kind != ListKind.custom) return;
    final l10n = context.l10n;
    final db = ref.read(userDatabaseProvider);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.rename),
              onTap: () => Navigator.pop(context, 'rename'),
            ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.error),
              title: Text(l10n.delete, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'rename') {
      final name = await showTextInputDialog(context, title: l10n.rename, initial: list.name);
      if (name != null) await db.renameList(list.id, name);
    } else if (action == 'delete') {
      if (await confirmDelete(context, l10n.deleteListConfirm(list.name))) await db.deleteList(list.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final lists = ref.watch(userListsProvider).value ?? const [];
    final summaries = ref.watch(listSummariesProvider).value ?? const {};
    final collection = lists.where((l) => l.kind == ListKind.collection).firstOrNull;
    final collectionSummary = summaries[collection?.id] ?? ListSummary.empty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navCollection),
        actions: [
          IconButton(
            tooltip: l10n.newList,
            onPressed: () => _newList(context, ref),
            icon: const Icon(Icons.playlist_add_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (collection != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.go(Routes.list(collection.id)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.collectionValue, style: TextStyle(color: muted)),
                        const SizedBox(height: 4),
                        Text(
                          formatEuro(collectionSummary.valueCents, locale),
                          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700).tabular,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.cardsAndUnique(collectionSummary.cards, collectionSummary.unique),
                          style: TextStyle(color: muted).tabular,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text(
              l10n.sectionLists.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(color: muted, letterSpacing: 1.1, fontWeight: FontWeight.w600),
            ),
          ),
          for (final list in lists)
            Builder(builder: (context) {
              final s = summaries[list.id] ?? ListSummary.empty;
              return ListTile(
                leading: Icon(listIcon(list.kind)),
                title: Text(listDisplayName(context, list)),
                subtitle: Text(l10n.cardsCount(s.cards)),
                trailing: Text(formatEuro(s.valueCents, locale), style: const TextStyle(fontWeight: FontWeight.w600).tabular),
                onTap: () => context.go(Routes.list(list.id)),
                onLongPress: () => _listMenu(context, ref, list),
              );
            }),
          ListTile(
            leading: const Icon(Icons.add_rounded),
            title: Text(l10n.newList),
            onTap: () => _newList(context, ref),
          ),
        ],
      ),
    );
  }
}
