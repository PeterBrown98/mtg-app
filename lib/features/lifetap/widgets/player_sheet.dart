import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/user/user_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../players/widgets/card_art_picker.dart';
import '../../players/widgets/player_visuals.dart';
import '../game_setup.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../../../shared/widgets/user_dialogs.dart';
import '../game_controller.dart';
import '../model/counters.dart';
import '../model/game_state.dart';
import 'player_panel.dart';

/// Scheda di un giocatore: nome, colore, contatori (dal registry), danni da comandante,
/// monarca e iniziativa.
Future<void> showPlayerSheet(BuildContext context, int playerId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(heightFactor: 0.8, child: _PlayerSheet(playerId: playerId)),
    );

class _PlayerSheet extends ConsumerWidget {
  const _PlayerSheet({required this.playerId});
  final int playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final game = ref.watch(gameProvider);
    if (game == null) return const SizedBox.shrink();
    final controller = ref.read(gameProvider.notifier);
    final p = game.player(playerId);

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
          child: Text(
            text.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ListTile(
          title: Text(p.name, style: theme.textTheme.titleLarge),
          trailing: IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final name = await showTextInputDialog(context, title: l10n.rename, initial: p.name);
              if (name != null) controller.update((g) => g.rename(playerId, name));
            },
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (var i = 0; i < kPlayerColors.length; i++)
                GestureDetector(
                  onTap: () => controller.update((g) => g.setColor(playerId, i)),
                  child: Container(
                    width: 36,
                    height: 36,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: kPlayerColors[i],
                      shape: BoxShape.circle,
                      border: Border.all(color: p.colorIndex == i ? Colors.white : Colors.transparent, width: 3),
                    ),
                  ),
                ),
            ],
          ),
        ),
        header(l10n.deckInGame),
        ListTile(
          leading: p.look.hasArt
              ? PlayerDeckArt(
                  scryfallUuid: p.look.artUuid,
                  partnerScryfallUuid: p.look.partnerArtUuid,
                  imageFile: p.look.artFile,
                  width: 64,
                  height: 46,
                )
              : const SizedBox(width: 64, height: 46, child: Icon(Icons.style_outlined)),
          title: Text(p.look.deckName ?? l10n.noDeck),
          trailing: const Icon(Icons.swap_horiz_rounded),
          onTap: () => changeSeatDeck(context, ref, playerId),
        ),
        header(l10n.counters),
        for (final def in kPlayerCounters)
          PlayerCounterWidget(
            definition: def,
            value: p.counter(def.id),
            onChanged: (v) => controller.update((g) => g.setCounter(playerId, def.id, v)),
          ),
        if (game.commanderDamageEnabled) ...[
          header(l10n.commanderDamage),
          for (final opponent in game.players.where((o) => o.id != playerId))
            ListTile(
              leading: CircleAvatar(radius: 10, backgroundColor: kPlayerColors[opponent.colorIndex % kPlayerColors.length]),
              title: Text(l10n.commanderDamageFrom(opponent.name)),
              subtitle: (p.commanderDamage[opponent.id] ?? 0) >= kCommanderDamageLethal
                  ? Text(l10n.commanderDamageLethal, style: TextStyle(color: theme.colorScheme.error))
                  : null,
              trailing: QuantityStepper(
                quantity: p.commanderDamage[opponent.id] ?? 0,
                onChanged: (v) => controller.update(
                  (g) => g.changeCommanderDamage(playerId, opponent.id, v - (p.commanderDamage[opponent.id] ?? 0)),
                ),
              ),
            ),
        ],
        header(l10n.gameStatus),
        SwitchListTile(
          secondary: const Icon(Icons.emoji_events_outlined),
          title: Text(l10n.monarch),
          value: game.monarchId == playerId,
          onChanged: (v) => controller.update((g) => g.setMonarch(v ? playerId : null)),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.explore_outlined),
          title: Text(l10n.initiative),
          value: game.initiativeId == playerId,
          onChanged: (v) => controller.update((g) => g.setInitiative(v ? playerId : null)),
        ),
      ],
    );
  }
}

/// Cambio di mazzo (e quindi d'illustrazione) durante la partita: uno dei mazzi del
/// giocatore, l'illustrazione di una carta o nessuno. Il mazzo resta anche per la prossima partita.
Future<void> changeSeatDeck(BuildContext context, WidgetRef ref, int playerId) async {
  final l10n = context.l10n;
  final game = ref.read(gameProvider);
  if (game == null) return;
  final db = ref.read(userDatabaseProvider);
  final p = game.player(playerId);
  final profileId = p.look.profileId;
  final decks = profileId == null ? const <PlayerDeck>[] : await db.watchPlayerDecks(profileId).first;
  if (!context.mounted) return;
  final chosen = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => ListView(
      shrinkWrap: true,
      children: [
        for (final d in decks)
          ListTile(
            leading: PlayerDeckArt.of(d, width: 64, height: 46),
            title: Text(d.name),
            selected: d.id == p.look.playerDeckId,
            onTap: () => Navigator.pop(context, d),
          ),
        ListTile(
          leading: const SizedBox(width: 64, child: Icon(Icons.image_search_rounded)),
          title: Text(l10n.deckArtFromCard),
          onTap: () => Navigator.pop(context, 'card'),
        ),
        ListTile(
          leading: const SizedBox(width: 64, child: Icon(Icons.block_rounded)),
          title: Text(l10n.noDeck),
          onTap: () => Navigator.pop(context, false),
        ),
      ],
    ),
  );
  if (chosen == null || !context.mounted) return;
  final controller = ref.read(gameProvider.notifier);
  final seat = game.players.indexWhere((x) => x.id == playerId);
  void remember(int? deckId) {
    if (profileId == null) return;
    ref.read(lastGameSetupProvider.notifier).amend((s) => s.withDeck(seat, profileId, deckId), players: game.players.length);
  }

  switch (chosen) {
    case PlayerDeck d:
      controller.update((g) => g.setLook(
            playerId,
            p.look.withDeck(
              playerDeckId: d.id,
              deckName: d.name,
              artUuid: d.scryfallUuid,
              partnerArtUuid: d.scryfallUuid == null ? null : d.partnerScryfallUuid,
              artFile: d.imageFile,
            ),
          ));
      await db.markPlayerDeckUsed(d.id);
      remember(d.id);
    case 'card':
      final art = await showCardArtPicker(context);
      if (art == null) return;
      controller.update((g) => g.setLook(playerId, p.look.withDeck(deckName: art.name, artUuid: art.scryfallUuid)));
    default:
      controller.update((g) => g.setLook(playerId, p.look.withDeck()));
      remember(null);
  }
}

/// Riga generica di un contatore definito nel registry [kPlayerCounters].
class PlayerCounterWidget extends StatelessWidget {
  const PlayerCounterWidget({super.key, required this.definition, required this.value, required this.onChanged});

  final PlayerCounterDefinition definition;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lethal = definition.lethalAt != null && value >= definition.lethalAt!;
    return ListTile(
      leading: Icon(definition.icon, color: definition.color),
      title: Text(definition.label(l10n)),
      subtitle: lethal ? Text(l10n.lethal, style: TextStyle(color: Theme.of(context).colorScheme.error)) : null,
      trailing: QuantityStepper(quantity: value, onChanged: onChanged),
    );
  }
}
