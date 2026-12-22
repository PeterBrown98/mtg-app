import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/user/user_database.dart';
import '../../core/database/user/user_providers.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../../shared/widgets/user_dialogs.dart';
import 'deck_providers.dart';
import 'widgets/folder_picker.dart';

/// Mazzi organizzati in cartelle e sottocartelle. Tocco su una cartella = entra; indietro
/// = cartella superiore. Pressione prolungata = selezione multipla (sposta, duplica, elimina).
class DecksScreen extends ConsumerStatefulWidget {
  const DecksScreen({super.key});

  @override
  ConsumerState<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends ConsumerState<DecksScreen> {
  int? _folderId;
  final Set<int> _selDecks = {};
  final Set<int> _selFolders = {};

  UserDatabase get _db => ref.read(userDatabaseProvider);
  bool get _selecting => _selDecks.isNotEmpty || _selFolders.isNotEmpty;

  void _clearSelection() => setState(() {
        _selDecks.clear();
        _selFolders.clear();
      });

  void _toggle(Set<int> set, int id) {
    HapticFeedback.selectionClick();
    setState(() => set.contains(id) ? set.remove(id) : set.add(id));
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

  static IconData _layoutIcon(int columns) => switch (columns) {
        1 => Icons.view_agenda_outlined,
        2 => Icons.grid_view_rounded,
        _ => Icons.apps_rounded,
      };

  Future<void> _newDeck() async {
    final input = await showNewDeckDialog(context);
    if (input == null) return;
    final id = await _db.createDeck(input.name, input.format, folderId: _folderId);
    if (mounted) context.go(Routes.deck(id));
  }

  Future<void> _newFolder() async {
    final l10n = context.l10n;
    final name = await showTextInputDialog(context, title: l10n.newFolder, confirmLabel: l10n.create);
    if (name != null) await _db.createDeckFolder(name, parentId: _folderId);
  }

  // ------------------------------------------------------------------ mazzi

  Future<void> _deckAction(String action, Deck deck) async {
    final l10n = context.l10n;
    switch (action) {
      case 'rename':
        final name = await showTextInputDialog(context, title: l10n.rename, initial: deck.name);
        if (name != null) await _db.updateDeck(deck.id, name: name);
      case 'duplicate':
        await _db.duplicateDeck(deck.id, name: l10n.deckCopyName(deck.name));
        _snack(l10n.deckDuplicated);
      case 'copy':
        final target = await showFolderPicker(context, ref, title: l10n.copyToFolder, current: deck.folderId);
        if (target == null) return;
        await _db.duplicateDeck(deck.id, name: l10n.deckCopyName(deck.name), folderId: () => target.id);
        _snack(l10n.deckDuplicated);
      case 'move':
        final target = await showFolderPicker(context, ref, title: l10n.moveToFolder, current: deck.folderId);
        if (target != null) await _db.moveDecks([deck.id], target.id);
      case 'delete':
        if (await confirmDelete(context, l10n.deleteDeckConfirm(deck.name))) await _db.deleteDeck(deck.id);
    }
  }

  // ------------------------------------------------------------------ cartelle

  Future<void> _folderAction(String action, DeckFolder folder, List<DeckFolder> all) async {
    final l10n = context.l10n;
    switch (action) {
      case 'rename':
        final name = await showTextInputDialog(context, title: l10n.rename, initial: folder.name);
        if (name != null) await _db.renameDeckFolder(folder.id, name);
      case 'move':
        final target = await showFolderPicker(
          context,
          ref,
          title: l10n.moveToFolder,
          current: folder.parentId,
          exclude: folderDescendants(all, folder.id),
        );
        if (target != null) await _db.moveDeckFolder(folder.id, target.id);
      case 'delete':
        if (await confirmDelete(context, l10n.deleteFolderConfirm(folder.name))) {
          await _db.deleteDeckFolder(folder.id);
        }
    }
  }

  // ------------------------------------------------------------------ selezione

  Future<void> _bulkMove(List<DeckFolder> all) async {
    final l10n = context.l10n;
    final exclude = {for (final id in _selFolders) ...folderDescendants(all, id)};
    final target = await showFolderPicker(context, ref, title: l10n.moveToFolder, current: _folderId, exclude: exclude);
    if (target == null) return;
    await _db.moveDecks(_selDecks, target.id);
    for (final id in _selFolders) {
      await _db.moveDeckFolder(id, target.id);
    }
    if (mounted) _clearSelection();
  }

  Future<void> _bulkDuplicate(List<Deck> decks) async {
    final l10n = context.l10n;
    for (final d in decks.where((d) => _selDecks.contains(d.id))) {
      await _db.duplicateDeck(d.id, name: l10n.deckCopyName(d.name));
    }
    if (!mounted) return;
    _snack(l10n.deckDuplicated);
    _clearSelection();
  }

  Future<void> _bulkDelete() async {
    final l10n = context.l10n;
    final message = [
      if (_selDecks.isNotEmpty) l10n.deleteDecksConfirm(_selDecks.length),
      if (_selFolders.isNotEmpty) l10n.deleteFoldersNote,
    ].join('\n\n');
    if (!await confirmDelete(context, message)) return;
    await _db.deleteDecks(_selDecks);
    for (final id in _selFolders) {
      await _db.deleteDeckFolder(id);
    }
    if (mounted) _clearSelection();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final allDecks = ref.watch(decksProvider).value;
    final folders = ref.watch(deckFoldersProvider).value ?? const <DeckFolder>[];
    final summaries = ref.watch(deckSummariesProvider).value ?? const {};
    final columns = ref.watch(deckListColumnsProvider);

    // La cartella aperta potrebbe essere stata eliminata (es. da un ripristino).
    if (_folderId != null && folders.isNotEmpty && !folders.any((f) => f.id == _folderId)) _folderId = null;
    final path = folderPath(folders, _folderId);
    final subfolders = folders.where((f) => f.parentId == _folderId).toList();
    final decks = (allDecks ?? const <Deck>[]).where((d) => d.folderId == _folderId).toList();

    final contextualBar = AppBar(
      leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: _clearSelection),
      title: Text(l10n.selectedItems(_selDecks.length + _selFolders.length)),
      actions: [
        IconButton(
          tooltip: l10n.selectAll,
          icon: const Icon(Icons.select_all_rounded),
          onPressed: () => setState(() {
            _selDecks.addAll(decks.map((d) => d.id));
            _selFolders.addAll(subfolders.map((f) => f.id));
          }),
        ),
        IconButton(
          tooltip: l10n.moveToFolder,
          icon: const Icon(Icons.drive_file_move_outline),
          onPressed: () => _bulkMove(folders),
        ),
        if (_selDecks.isNotEmpty)
          IconButton(
            tooltip: l10n.duplicate,
            icon: const Icon(Icons.copy_all_rounded),
            onPressed: () => _bulkDuplicate(decks),
          ),
        IconButton(tooltip: l10n.delete, icon: const Icon(Icons.delete_outline_rounded), onPressed: _bulkDelete),
      ],
    );

    final normalBar = AppBar(
      leading: _folderId == null
          ? null
          : IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => setState(() => _folderId = path.length > 1 ? path[path.length - 2].id : null),
            ),
      title: Text(path.isEmpty ? l10n.navDecks : path.last.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        PopupMenuButton<int>(
          tooltip: l10n.layoutTitle,
          icon: Icon(_layoutIcon(columns)),
          initialValue: columns,
          onSelected: (c) {
            HapticFeedback.selectionClick();
            ref.read(deckListColumnsProvider.notifier).set(c);
          },
          itemBuilder: (_) => [
            for (final c in const [1, 2, 3])
              CheckedPopupMenuItem(
                value: c,
                checked: c == columns,
                child: Row(children: [
                  Icon(_layoutIcon(c), size: 20),
                  const SizedBox(width: 12),
                  Text(c == 1 ? l10n.layoutRows : l10n.layoutColumns(c)),
                ]),
              ),
          ],
        ),
        IconButton(tooltip: l10n.newFolder, icon: const Icon(Icons.create_new_folder_outlined), onPressed: _newFolder),
      ],
    );

    return PopScope(
      canPop: !_selecting && _folderId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_selecting) {
          _clearSelection();
        } else {
          setState(() => _folderId = path.length > 1 ? path[path.length - 2].id : null);
        }
      },
      child: Scaffold(
        appBar: _selecting ? contextualBar : normalBar,
        floatingActionButton: _selecting
            ? null
            : FloatingActionButton.extended(
                onPressed: _newDeck,
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.newDeck),
              ),
        body: allDecks == null
            ? const SizedBox.shrink()
            : CustomScrollView(
                slivers: [
                  if (path.isNotEmpty) SliverToBoxAdapter(child: _Breadcrumb(path: path, onOpen: (id) => setState(() => _folderId = id))),
                  if (subfolders.isEmpty && decks.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: PlaceholderView(
                        icon: _folderId == null ? Icons.style_outlined : Icons.folder_open_rounded,
                        message: _folderId == null && folders.isEmpty ? l10n.decksEmptyHint : l10n.folderEmpty,
                      ),
                    ),
                  if (subfolders.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      sliver: SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          mainAxisExtent: columns == 3 ? 92 : (columns == 2 ? 64 : 66),
                        ),
                        itemCount: subfolders.length,
                        itemBuilder: (context, i) {
                          final f = subfolders[i];
                          return _FolderTile(
                            name: f.name,
                            summary: l10n.folderSummary(
                              allDecks.where((d) => d.folderId == f.id).length,
                              folders.where((x) => x.parentId == f.id).length,
                            ),
                            columns: columns,
                            selected: _selFolders.contains(f.id),
                            showMenu: !_selecting,
                            onTap: () => _selecting ? _toggle(_selFolders, f.id) : setState(() => _folderId = f.id),
                            onLongPress: () => _toggle(_selFolders, f.id),
                            onMenu: (a) => _folderAction(a, f, folders),
                          );
                        },
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, subfolders.isEmpty ? 4 : 12, 16, 96),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: columns == 1 ? 12 : 10,
                        crossAxisSpacing: 10,
                        mainAxisExtent: switch (columns) { 1 => 120, 2 => 150, _ => 170 },
                      ),
                      itemCount: decks.length,
                      itemBuilder: (context, i) {
                        final deck = decks[i];
                        final summary = summaries[deck.id] ?? DeckSummary.empty;
                        return _DeckCardTile(
                          name: deck.name,
                          format: deckFormatName(context, deck.format),
                          summary: summary,
                          coverUuid: deck.coverScryfallUuid ?? summary.coverUuid,
                          columns: columns,
                          selected: _selDecks.contains(deck.id),
                          showMenu: !_selecting,
                          onTap: () => _selecting ? _toggle(_selDecks, deck.id) : context.go(Routes.deck(deck.id)),
                          onLongPress: () => _toggle(_selDecks, deck.id),
                          onMenu: (a) => _deckAction(a, deck),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Percorso della cartella aperta: "Mazzi › Commander › Amici", ogni voce è toccabile.
class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.path, required this.onOpen});
  final List<DeckFolder> path;
  final ValueChanged<int?> onOpen;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget crumb(String text, int? id, {bool last = false}) => InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: last ? null : () => onOpen(id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: last ? null : muted,
                fontWeight: last ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        crumb(context.l10n.navDecks, null),
        for (final (i, f) in path.indexed) ...[
          Icon(Icons.chevron_right_rounded, size: 16, color: muted),
          crumb(f.name, f.id, last: i == path.length - 1),
        ],
      ]),
    );
  }
}

class _DeckCardTile extends StatelessWidget {
  const _DeckCardTile({
    required this.name,
    required this.format,
    required this.summary,
    required this.coverUuid,
    required this.columns,
    required this.selected,
    required this.showMenu,
    required this.onTap,
    required this.onLongPress,
    required this.onMenu,
  });

  final String name;
  final String format;
  final DeckSummary summary;
  final String? coverUuid;
  final int columns;
  final bool selected;
  final bool showMenu;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<String> onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);

    final compact = columns > 1;
    final small = columns == 3;
    final details = '$format · ${l10n.cardsCount(summary.cards)}';
    final value = formatEuro(summary.valueCents, locale);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(small ? 12 : 16),
        side: selected ? BorderSide(color: scheme.primary, width: 3) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (coverUuid != null)
              CachedNetworkImage(
                imageUrl: scryfallImageUrl(coverUuid!, size: ScryfallImageSize.artCrop),
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.3),
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              )
            else
              ColoredBox(
                color: scheme.surfaceContainerHigh,
                child: Icon(Icons.style_outlined, size: compact ? 36 : 44, color: scheme.onSurfaceVariant.withValues(alpha: 0.4)),
              ),
            // Sfumatura per la leggibilità del testo sopra l'arte: da sinistra in riga, dal basso in tabella.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: compact
                    ? LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        stops: const [0, 0.55, 1],
                        colors: [
                          Colors.black.withValues(alpha: 0.92),
                          Colors.black.withValues(alpha: 0.45),
                          Colors.black.withValues(alpha: 0.05),
                        ],
                      )
                    : LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Colors.black.withValues(alpha: 0.88), Colors.black.withValues(alpha: 0.25)],
                      ),
              ),
            ),
            if (selected) ColoredBox(color: scheme.primary.withValues(alpha: 0.25)),
            Padding(
              padding: EdgeInsets.all(small ? 8 : (compact ? 12 : 16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    name,
                    maxLines: compact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: small ? 13 : (compact ? 15 : 18),
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: small ? 2 : 4),
                  if (compact) ...[
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: small ? 10.5 : 12).tabular,
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: small ? 11 : 12.5,
                        fontWeight: FontWeight.w600,
                      ).tabular,
                    ),
                  ] else
                    Text(
                      '$details · $value',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13).tabular,
                    ),
                ],
              ),
            ),
            if (selected)
              Positioned(
                top: small ? 6 : 10,
                left: small ? 6 : 12,
                child: Icon(Icons.check_circle_rounded, color: scheme.primary, size: small ? 22 : 26),
              ),
            if (showMenu)
              Positioned(
                top: 0,
                right: 0,
                child: PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: Colors.white, size: small ? 20 : 24),
                  padding: EdgeInsets.zero,
                  style: small ? IconButton.styleFrom(minimumSize: const Size(32, 32), tapTargetSize: MaterialTapTargetSize.shrinkWrap) : null,
                  onSelected: onMenu,
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
                    PopupMenuItem(value: 'duplicate', child: Text(l10n.duplicate)),
                    PopupMenuItem(value: 'copy', child: Text(l10n.copyToFolder)),
                    PopupMenuItem(value: 'move', child: Text(l10n.moveToFolder)),
                    PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Cartella: in riga icona, nome e contenuto; in tabella a 3 colonne icona sopra e testo sotto.
class _FolderTile extends StatelessWidget {
  const _FolderTile({
    required this.name,
    required this.summary,
    required this.columns,
    required this.selected,
    required this.showMenu,
    required this.onTap,
    required this.onLongPress,
    required this.onMenu,
  });

  final String name;
  final String summary;
  final int columns;
  final bool selected;
  final bool showMenu;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<String> onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final small = columns == 3;
    final icon = Icon(
      selected ? Icons.check_circle_rounded : Icons.folder_rounded,
      color: scheme.primary,
      size: small ? 26 : 24,
    );
    final menu = showMenu
        ? PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, size: small ? 18 : 22, color: muted),
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(minimumSize: const Size(32, 32), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            onSelected: onMenu,
            itemBuilder: (_) => [
              PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
              PopupMenuItem(value: 'move', child: Text(l10n.moveToFolder)),
              PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
            ],
          )
        : null;
    final title = Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontWeight: FontWeight.w600, fontSize: small ? 13 : 15),
    );
    final subtitle = Text(
      summary,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: muted, fontSize: small ? 11 : 12.5),
    );

    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.16) : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(small ? 12 : 14),
        side: BorderSide(color: selected ? scheme.primary : scheme.outline, width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: small
            ? Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [icon, const Spacer(), title, subtitle],
                    ),
                  ),
                  if (menu != null) Positioned(top: 2, right: 0, child: menu),
                ],
              )
            : Padding(
                padding: EdgeInsets.only(left: columns == 1 ? 16 : 12, right: 4),
                child: Row(
                  children: [
                    icon,
                    SizedBox(width: columns == 1 ? 16 : 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [title, const SizedBox(height: 2), subtitle],
                      ),
                    ),
                    ?menu,
                  ],
                ),
              ),
      ),
    );
  }
}
