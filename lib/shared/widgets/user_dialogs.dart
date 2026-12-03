import 'package:material_ui/material_ui.dart';

import '../../core/database/user/deck_formats.dart';
import '../../core/database/user/user_database.dart';
import '../../core/l10n/l10n.dart';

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

IconData listIcon(ListKind kind) => switch (kind) {
      ListKind.collection => Icons.collections_bookmark_outlined,
      ListKind.wishlist => Icons.star_outline_rounded,
      ListKind.trade => Icons.swap_horiz_rounded,
      ListKind.custom => Icons.list_alt_rounded,
    };

String deckFormatName(BuildContext context, String format) =>
    deckFormatLabel(format, casualLabel: context.l10n.formatCasual);

/// Chiede il nome di una nuova lista. Ritorna null se annullato.
Future<String?> showNewListDialog(BuildContext context) async {
  final l10n = context.l10n;
  final controller = TextEditingController();
  final name = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.newList),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l10n.listName),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.create)),
      ],
    ),
  );
  controller.dispose();
  return (name == null || name.trim().isEmpty) ? null : name.trim();
}

/// Chiede nome e formato di un nuovo mazzo. Ritorna null se annullato.
Future<({String name, String format})?> showNewDeckDialog(BuildContext context) async {
  final l10n = context.l10n;
  final controller = TextEditingController();
  var format = kDeckFormats.first;
  final result = await showDialog<({String name, String format})>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.newDeck),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.deckName),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: format,
              decoration: InputDecoration(labelText: l10n.deckFormat),
              items: [
                for (final f in kDeckFormats) DropdownMenuItem(value: f, child: Text(deckFormatName(context, f))),
              ],
              onChanged: (f) => setState(() => format = f ?? format),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, (name: controller.text, format: format)),
            child: Text(l10n.create),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
  return (result == null || result.name.trim().isEmpty) ? null : (name: result.name.trim(), format: result.format);
}
