import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/user/user_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/user_dialogs.dart';

/// Cartelle dei mazzi.
final deckFoldersProvider = StreamProvider<List<DeckFolder>>(
  (ref) => ref.watch(userDatabaseProvider).watchDeckFolders(),
);

/// Cartella scelta (id null = radice "Mazzi").
typedef FolderChoice = ({int? id});

/// Cartelle in ordine ad albero (genitore prima dei figli) con la profondità.
List<(DeckFolder, int)> folderTree(List<DeckFolder> folders) {
  final out = <(DeckFolder, int)>[];
  void visit(int? parent, int depth) {
    for (final f in folders.where((f) => f.parentId == parent)) {
      out.add((f, depth));
      visit(f.id, depth + 1);
    }
  }

  visit(null, 0);
  return out;
}

/// Percorso dalla radice alla cartella [folderId] (inclusa).
List<DeckFolder> folderPath(List<DeckFolder> folders, int? folderId) {
  final byId = {for (final f in folders) f.id: f};
  final path = <DeckFolder>[];
  var current = byId[folderId];
  while (current != null && path.length <= folders.length) {
    path.insert(0, current);
    current = byId[current.parentId];
  }
  return path;
}

/// Scelta di una cartella di destinazione (albero completo, con la radice e la creazione
/// di una nuova cartella). [exclude]: cartelle non selezionabili (es. sé stessa e le sue
/// sottocartelle quando si sposta una cartella).
Future<FolderChoice?> showFolderPicker(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  int? current,
  Set<int> exclude = const {},
}) async {
  final l10n = context.l10n;
  final folders = ref.read(deckFoldersProvider).value ?? const <DeckFolder>[];
  final scheme = Theme.of(context).colorScheme;
  final result = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ListTile(
            leading: Icon(Icons.style_rounded, color: scheme.primary),
            title: Text(l10n.navDecks),
            trailing: current == null ? const Icon(Icons.check_rounded) : null,
            onTap: () => Navigator.pop(context, (id: null)),
          ),
          for (final (f, depth) in folderTree(folders))
            ListTile(
              enabled: !exclude.contains(f.id),
              contentPadding: EdgeInsets.only(left: 16.0 + 20 * (depth + 1), right: 16),
              leading: const Icon(Icons.folder_rounded),
              title: Text(f.name),
              trailing: current == f.id ? const Icon(Icons.check_rounded) : null,
              onTap: () => Navigator.pop(context, (id: f.id)),
            ),
          ListTile(
            leading: const Icon(Icons.create_new_folder_outlined),
            title: Text(l10n.newFolder),
            onTap: () => Navigator.pop(context, 'new'),
          ),
        ],
      ),
    ),
  );
  if (result == 'new') {
    if (!context.mounted) return null;
    final name = await showTextInputDialog(context, title: l10n.newFolder, confirmLabel: l10n.create);
    if (name == null) return null;
    return (id: await ref.read(userDatabaseProvider).createDeckFolder(name));
  }
  return result is FolderChoice ? result : null;
}
