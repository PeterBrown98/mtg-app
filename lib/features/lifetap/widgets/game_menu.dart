import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/user_dialogs.dart';
import '../game_controller.dart';
import '../model/game_state.dart';
import '../reactions/reaction_settings.dart';

const List<int> kDice = [4, 6, 8, 10, 12, 20];

/// Cosa fare alla chiusura del menu.
enum GameMenuResult { ended, arrangeSeats }

/// Azioni sulla partita: utilità da tavolo, giorno/notte, posti, annulla, ricomincia, termina.
Future<GameMenuResult?> showGameMenu(BuildContext context) => showModalBottomSheet<GameMenuResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _GameMenu(),
    );

class _GameMenu extends ConsumerWidget {
  const _GameMenu();

  Future<void> _showResult(BuildContext context, String title, String result) {
    HapticFeedback.heavyImpact();
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, textAlign: TextAlign.center),
        content: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.4, end: 1),
          duration: const Duration(milliseconds: 350),
          curve: Curves.elasticOut,
          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          child: Text(
            result,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w700).tabular,
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final random = ref.read(randomProvider);
    final muted = ref.watch(reactionsMutedProvider);
    if (game == null) return const SizedBox.shrink();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.rollDie, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in kDice)
                  ActionChip(
                    label: Text('d$d'),
                    onPressed: () => _showResult(context, 'd$d', '${random.nextInt(d) + 1}'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.monetization_on_outlined),
                  label: Text(l10n.flipCoin),
                  onPressed: () => _showResult(context, l10n.flipCoin, random.nextBool() ? l10n.coinHeads : l10n.coinTails),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.casino_outlined),
                  label: Text(l10n.firstPlayer),
                  onPressed: () {
                    final p = game.players[random.nextInt(game.players.length)];
                    if (game.turnTracking) controller.update((g) => g.setActivePlayer(p.id));
                    _showResult(context, l10n.firstPlayer, p.name);
                  },
                ),
              ),
            ]),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: Icon(switch (game.dayNight) {
                DayNight.night => Icons.nightlight_round,
                _ => Icons.wb_sunny_outlined,
              }),
              label: Text(switch (game.dayNight) {
                null => l10n.dayNightStart,
                DayNight.day => l10n.dayNightIsDay,
                DayNight.night => l10n.dayNightIsNight,
              }),
              onPressed: () {
                HapticFeedback.selectionClick();
                controller.update((g) => g.cycleDayNight());
              },
            ),
            const Divider(height: 32),
            SwitchListTile(
              secondary: Icon(muted ? Icons.volume_off_rounded : Icons.campaign_outlined),
              title: Text(l10n.reactions),
              subtitle: Text(muted ? l10n.reactionsMuted : l10n.reactionsOn),
              value: !muted,
              onChanged: (_) => ref.read(reactionsMutedProvider.notifier).toggle(),
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz_rounded),
              title: Text(l10n.arrangeSeats),
              subtitle: Text(l10n.arrangeSeatsHint),
              onTap: () => Navigator.pop(context, GameMenuResult.arrangeSeats),
            ),
            ListTile(
              leading: const Icon(Icons.undo_rounded),
              title: Text(l10n.undo),
              enabled: controller.canUndo,
              onTap: () {
                controller.undo();
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt_rounded),
              title: Text(l10n.restartGame),
              onTap: () async {
                if (await confirmDelete(context, l10n.restartGameConfirm, confirmLabel: l10n.restartGame)) {
                  controller.update((g) => g.restart());
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.flag_outlined, color: Theme.of(context).colorScheme.error),
              title: Text(l10n.endGame, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              onTap: () async {
                if (await confirmDelete(context, l10n.endGameConfirm, confirmLabel: l10n.endGame)) {
                  controller.end();
                  if (context.mounted) Navigator.pop(context, GameMenuResult.ended);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
