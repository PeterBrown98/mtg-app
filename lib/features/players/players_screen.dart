import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../../shared/widgets/user_dialogs.dart';
import 'player_providers.dart';
import 'widgets/player_visuals.dart';

/// Elenco dei giocatori configurati (mazzi, immagini, frasi) per il Lifetap.
class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final name = await showTextInputDialog(context, title: l10n.newPlayer, hint: l10n.playerName, confirmLabel: l10n.create);
    if (name == null) return;
    final id = await ref.read(userDatabaseProvider).createPlayer(name);
    if (context.mounted) context.push(Routes.player(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final players = ref.watch(playersProvider).value;
    final counts = ref.watch(playerCountsProvider).value ?? const {};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.players)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(l10n.newPlayer),
      ),
      body: players == null
          ? const SizedBox.shrink()
          : players.isEmpty
              ? PlaceholderView(icon: Icons.groups_rounded, message: l10n.playersEmpty)
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 96),
                  itemCount: players.length,
                  itemBuilder: (context, i) {
                    final p = players[i];
                    final (decks, images, phrases) = counts[p.id] ?? (0, 0, 0);
                    return ListTile(
                      leading: PlayerAvatar.of(p, size: 46),
                      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        l10n.playerSummary(decks, images, phrases),
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(Routes.player(p.id)),
                    );
                  },
                ),
    );
  }
}
