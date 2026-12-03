import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/user/user_database.dart';
import '../../core/database/user/user_providers.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import 'user_dialogs.dart';

void showAddedSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 1)));
}

/// "Aggiungi a…": sceglie una lista o un mazzo (anche nuovi) a cui aggiungere una copia della carta.
Future<void> showAddToSheet(BuildContext context, {required CardRef card, required String cardName}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.75,
        child: _AddToSheet(card: card, cardName: cardName, hostContext: context),
      ),
    );

class _AddToSheet extends ConsumerWidget {
  const _AddToSheet({required this.card, required this.cardName, required this.hostContext});

  final CardRef card;
  final String cardName;

  /// Contesto della schermata sottostante, per lo snackbar dopo la chiusura del pannello.
  final BuildContext hostContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final db = ref.read(userDatabaseProvider);
    final lists = ref.watch(userListsProvider).value ?? const [];
    final decks = ref.watch(decksProvider).value ?? const [];

    Future<void> done(Future<void> action, String target) async {
      HapticFeedback.mediumImpact();
      await action;
      if (context.mounted) Navigator.pop(context);
      if (hostContext.mounted) showAddedSnackBar(hostContext, l10n.addedTo(target));
    }

    Widget header(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Text(l10n.addToTitle(cardName), style: theme.textTheme.titleMedium),
        ),
        header(l10n.sectionDecks),
        for (final deck in decks)
          ListTile(
            leading: const Icon(Icons.style_outlined),
            title: Text(deck.name),
            subtitle: Text(deckFormatName(context, deck.format)),
            onTap: () => done(db.addCardToDeck(deck.id, card), deck.name),
          ),
        ListTile(
          leading: const Icon(Icons.add_rounded),
          title: Text(l10n.newDeck),
          onTap: () async {
            final input = await showNewDeckDialog(context);
            if (input == null) return;
            final id = await db.createDeck(input.name, input.format);
            await done(db.addCardToDeck(id, card), input.name);
          },
        ),
        header(l10n.sectionLists),
        for (final list in lists)
          ListTile(
            leading: Icon(listIcon(list.kind)),
            title: Text(listDisplayName(context, list)),
            onTap: () => done(db.addOneToList(list.id, card), listDisplayName(context, list)),
          ),
        ListTile(
          leading: const Icon(Icons.add_rounded),
          title: Text(l10n.newList),
          onTap: () async {
            final name = await showNewListDialog(context);
            if (name == null) return;
            final id = await db.createList(name);
            await done(db.addOneToList(id, card), name);
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
