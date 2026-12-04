import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/user/user_database.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../shared/widgets/user_dialogs.dart';
import '../deckbuilder/deck_providers.dart';

/// Elenco dei tag proposti per le carte di tutti i mazzi: aggiungi, rinomina, elimina, riordina.
class DeckTagsScreen extends ConsumerStatefulWidget {
  const DeckTagsScreen({super.key});

  @override
  ConsumerState<DeckTagsScreen> createState() => _DeckTagsScreenState();
}

class _DeckTagsScreenState extends ConsumerState<DeckTagsScreen> {
  /// Ordine locale durante il trascinamento, per non aspettare il round-trip sul DB.
  List<DeckTag>? _pending;

  UserDatabase get _db => ref.read(userDatabaseProvider);

  Future<void> _add() async {
    final name = await showTextInputDialog(context, title: context.l10n.newTag);
    if (name != null) await _db.addDeckTag(name);
  }

  Future<void> _rename(DeckTag tag) async {
    final name = await showTextInputDialog(context, title: context.l10n.rename, initial: tag.name);
    if (name != null) await _db.renameDeckTag(tag.id, name);
  }

  Future<void> _delete(DeckTag tag) async {
    if (await confirmDelete(context, context.l10n.deleteTagConfirm(tag.name))) await _db.deleteDeckTag(tag.id);
  }

  Future<void> _reorder(List<DeckTag> tags, int from, int to) async {
    final list = [...tags];
    final moved = list.removeAt(from);
    list.insert(to, moved);
    setState(() => _pending = list);
    await _db.reorderDeckTags([for (final t in list) t.id]);
    if (mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final tags = _pending ?? ref.watch(deckTagsProvider).value ?? const <DeckTag>[];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deckTags)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newTag),
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        header: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text('${l10n.deckTagsHint}. ${l10n.deckTagsReorderHint}', style: TextStyle(color: muted)),
        ),
        itemCount: tags.length,
        onReorderItem: (from, to) => _reorder(tags, from, to),
        itemBuilder: (context, i) {
          final tag = tags[i];
          return ListTile(
            key: ValueKey(tag.id),
            leading: const Icon(Icons.sell_outlined),
            title: Text(tag.name),
            onTap: () => _rename(tag),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _delete(tag),
                ),
                ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle_rounded)),
              ],
            ),
          );
        },
      ),
    );
  }
}
