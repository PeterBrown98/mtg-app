import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'game_controller.dart';
import 'model/game_state.dart';
import 'widgets/game_menu.dart';
import 'widgets/player_panel.dart';
import 'widgets/player_sheet.dart';

/// Disposizione attorno al tavolo: per ogni giocatore la rotazione in quarti di giro
/// (0 = verso il basso dello schermo, 1/3 = verso i lati, 2 = verso l'alto).
/// Ogni riga è una colonna verticale di celle; le righe sono affiancate o impilate.
sealed class TableLayout {
  const TableLayout();
}

class _Cell extends TableLayout {
  const _Cell(this.index, this.quarterTurns);
  final int index;
  final int quarterTurns;
}

class _Split extends TableLayout {
  const _Split(this.axis, this.children, [this.flex]);
  final Axis axis;
  final List<TableLayout> children;
  final List<int>? flex;
}

/// Layout per numero di giocatori (ordine dei giocatori in senso orario).
TableLayout tableLayoutFor(int players) => switch (players) {
      2 => const _Split(Axis.vertical, [_Cell(0, 2), _Cell(1, 0)]),
      3 => const _Split(Axis.vertical, [
          _Cell(0, 2),
          _Split(Axis.horizontal, [_Cell(2, 1), _Cell(1, 3)]),
        ], [2, 3]),
      4 => const _Split(Axis.horizontal, [
          _Split(Axis.vertical, [_Cell(0, 1), _Cell(3, 1)]),
          _Split(Axis.vertical, [_Cell(1, 3), _Cell(2, 3)]),
        ]),
      5 => const _Split(Axis.vertical, [
          _Split(Axis.horizontal, [
            _Split(Axis.vertical, [_Cell(0, 1), _Cell(4, 1)]),
            _Split(Axis.vertical, [_Cell(1, 3), _Cell(2, 3)]),
          ]),
          _Cell(3, 0),
        ], [4, 2]),
      _ => const _Split(Axis.horizontal, [
          _Split(Axis.vertical, [_Cell(0, 1), _Cell(5, 1), _Cell(4, 1)]),
          _Split(Axis.vertical, [_Cell(1, 3), _Cell(2, 3), _Cell(3, 3)]),
        ]),
    };

/// Indici dei giocatori presenti in un layout (per verificare che non manchi nessuno).
List<int> layoutPlayerIndices(TableLayout layout) => switch (layout) {
      _Cell(:final index) => [index],
      _Split(:final children) => [for (final c in children) ...layoutPlayerIndices(c)],
    };

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Widget _build(TableLayout layout, GameState game) => switch (layout) {
        _Cell(:final index, :final quarterTurns) => RotatedBox(
            quarterTurns: quarterTurns,
            child: Builder(builder: (context) {
              final player = game.players[index];
              return PlayerPanel(
                player: player,
                defeated: game.isDefeated(player.id),
                isMonarch: game.monarchId == player.id,
                hasInitiative: game.initiativeId == player.id,
                commanderDamageEnabled: game.commanderDamageEnabled,
                onLifeChange: (d) => ref.read(gameProvider.notifier).update((g) => g.changeLife(player.id, d)),
                onOpenDetails: () => showPlayerSheet(context, player.id),
              );
            }),
          ),
        _Split(:final axis, :final children, :final flex) => Flex(
            direction: axis,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) Expanded(flex: flex?[i] ?? 1, child: _build(child, game)),
            ],
          ),
      };

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    if (game == null) return const Scaffold(backgroundColor: Colors.black);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: _build(tableLayoutFor(game.players.length), game)),
            Center(
              child: _CenterButton(
                dayNight: game.dayNight,
                onTap: () async {
                  final ended = await showGameMenu(context);
                  if (ended == true && context.mounted) context.pop();
                },
                onLongPress: () => context.pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pulsante centrale: tap = menu partita, pressione prolungata = esci (la partita resta salvata).
class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.dayNight, required this.onTap, required this.onLongPress});
  final DayNight? dayNight;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      onLongPress: onLongPress,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: Icon(
          switch (dayNight) {
            DayNight.day => Icons.wb_sunny_rounded,
            DayNight.night => Icons.nightlight_round,
            null => Icons.grid_view_rounded,
          },
          color: switch (dayNight) {
            DayNight.day => const Color(0xFFF5C451),
            DayNight.night => const Color(0xFF9AB6FF),
            null => Colors.white,
          },
        ),
      ),
    );
  }
}
