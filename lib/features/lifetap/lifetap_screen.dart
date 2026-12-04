import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';
import 'game_controller.dart';
import 'model/game_state.dart';
import 'widgets/player_panel.dart';

/// Tab Partita: configurazione di una nuova partita o ripresa di quella in corso.
class LifetapScreen extends ConsumerStatefulWidget {
  const LifetapScreen({super.key});

  @override
  ConsumerState<LifetapScreen> createState() => _LifetapScreenState();
}

class _LifetapScreenState extends ConsumerState<LifetapScreen> {
  int _players = 4;
  int _life = 40;
  bool _commanderDamage = true;

  static const _lifeOptions = [20, 30, 40];

  void _start() {
    HapticFeedback.mediumImpact();
    final l10n = context.l10n;
    ref.read(gameProvider.notifier).start(GameState.newGame(
          playerCount: _players,
          startingLife: _life,
          commanderDamage: _commanderDamage,
          defaultName: (i) => l10n.playerN(i + 1),
        ));
    context.push(Routes.game);
  }

  Future<void> _customLife() async {
    final controller = TextEditingController(text: '$_life');
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.startingLife),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, int.tryParse(controller.text)),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value > 0) setState(() => _life = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final game = ref.watch(gameProvider);

    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 10),
          child: Text(text, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navLifetap)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          if (game != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.gameInProgress, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      [
                        l10n.playersCount(game.players.length),
                        if (game.startedAt != null)
                          l10n.startedAt(DateFormat.Hm(Localizations.localeOf(context).toLanguageTag()).format(game.startedAt!)),
                      ].join(' · '),
                      style: TextStyle(color: muted),
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      for (final p in game.players)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: kPlayerColors[p.colorIndex % kPlayerColors.length],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('${p.life}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                    ]),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(onPressed: () => context.push(Routes.game), child: Text(l10n.resumeGame)),
                    ),
                  ],
                ),
              ),
            ),
          label(l10n.playersLabel),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [for (var n = 2; n <= 6; n++) ButtonSegment(value: n, label: Text('$n'))],
            selected: {_players},
            onSelectionChanged: (s) => setState(() => _players = s.first),
          ),
          label(l10n.startingLife),
          Wrap(
            spacing: 8,
            children: [
              for (final life in _lifeOptions)
                ChoiceChip(
                  label: Text('$life'),
                  selected: _life == life,
                  onSelected: (_) => setState(() {
                    _life = life;
                    _commanderDamage = life >= 40;
                  }),
                ),
              ChoiceChip(
                label: Text(_lifeOptions.contains(_life) ? l10n.custom : '${l10n.custom}: $_life'),
                selected: !_lifeOptions.contains(_life),
                onSelected: (_) => _customLife(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.commanderDamage),
            subtitle: Text(l10n.commanderDamageHint),
            value: _commanderDamage,
            onChanged: (v) => setState(() => _commanderDamage = v),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _start,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(game == null ? l10n.startGame : l10n.newGame),
          ),
          const SizedBox(height: 16),
          Text(l10n.lifetapHelp, style: TextStyle(color: muted, fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}
