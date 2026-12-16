import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';
import 'game_controller.dart';
import 'game_screen.dart';
import 'game_setup.dart';
import 'widgets/player_panel.dart';
import '../../core/database/user/user_database.dart';
import '../../core/providers.dart';
import '../players/player_providers.dart';
import '../players/widgets/player_visuals.dart';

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
  bool _turnTracking = true;

  /// Chi siede a ogni posto (null = ospite) e con quale mazzo.
  final List<({Player player, PlayerDeck? deck})?> _seats = List.filled(6, null);

  static const _lifeOptions = [20, 30, 40];

  /// Posto scelto nello schema del tavolo, in attesa del secondo tocco per lo scambio.
  int? _swapFrom;

  void _tapPreviewSeat(int index) {
    HapticFeedback.selectionClick();
    final from = _swapFrom;
    setState(() {
      if (from == null || from == index) {
        _swapFrom = from == index ? null : index;
      } else {
        final tmp = _seats[from];
        _seats[from] = _seats[index];
        _seats[index] = tmp;
        _swapFrom = null;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _restoreLastSetup();
  }

  /// Riparte dall'ultima configurazione usata.
  Future<void> _restoreLastSetup() async {
    final setup = ref.read(lastGameSetupProvider);
    if (setup == null) return;
    final seats = await resolveSeats(ref.read(userDatabaseProvider), setup);
    if (!mounted) return;
    setState(() {
      _players = setup.players;
      _life = setup.life;
      _commanderDamage = setup.commanderDamage;
      _turnTracking = setup.turnTracking;
      for (var i = 0; i < _seats.length; i++) {
        _seats[i] = seats.elementAtOrNull(i);
      }
    });
  }

  Future<void> _start() async {
    HapticFeedback.mediumImpact();
    final l10n = context.l10n;
    await launchGame(
      ref,
      GameSetup(
        players: _players,
        life: _life,
        commanderDamage: _commanderDamage,
        turnTracking: _turnTracking,
        seats: [
          for (final seat in _seats.take(_players))
            seat == null ? null : (playerId: seat.player.id, deckId: seat.deck?.id),
        ],
      ),
      defaultName: (i) => l10n.playerN(i + 1),
    );
    if (mounted) context.push(Routes.game);
  }

  Future<void> _pickSeat(int index) async {
    final l10n = context.l10n;
    final db = ref.read(userDatabaseProvider);
    final players = await db.watchPlayers().first;
    if (!mounted) return;
    final taken = {for (final (i, s) in _seats.take(_players).indexed) if (s != null && i != index) s.player.id};
    final chosen = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: kPlayerColors[index % kPlayerColors.length],
              child: const Icon(Icons.person_outline_rounded, color: Colors.white),
            ),
            title: Text(l10n.guestPlayer),
            subtitle: Text(l10n.playerN(index + 1)),
            onTap: () => Navigator.pop(context, false),
          ),
          for (final p in players.where((p) => !taken.contains(p.id)))
            ListTile(
              leading: PlayerAvatar.of(p, size: 40),
              title: Text(p.name),
              onTap: () => Navigator.pop(context, p),
            ),
        ],
      ),
    );
    if (chosen == null) return;
    if (chosen is Player) {
      final decks = await db.watchPlayerDecks(chosen.id).first;
      setState(() => _seats[index] = (player: chosen, deck: decks.firstOrNull));
    } else {
      setState(() => _seats[index] = null);
    }
  }

  Future<void> _pickDeck(int index) async {
    final seat = _seats[index];
    if (seat == null) return;
    final l10n = context.l10n;
    final decks = await ref.read(userDatabaseProvider).watchPlayerDecks(seat.player.id).first;
    if (!mounted) return;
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
              selected: d.id == seat.deck?.id,
              onTap: () => Navigator.pop(context, d),
            ),
          ListTile(
            leading: const SizedBox(width: 64, child: Icon(Icons.block_rounded)),
            title: Text(l10n.noDeck),
            onTap: () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
    if (chosen == null) return;
    setState(() => _seats[index] = (player: seat.player, deck: chosen is PlayerDeck ? chosen : null));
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
    final hasProfiles = (ref.watch(playersProvider).value ?? const []).isNotEmpty;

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
            onSelectionChanged: (s) => setState(() {
              _players = s.first;
              _swapFrom = null;
            }),
          ),
          label(l10n.whoPlays),
          if (!hasProfiles)
            Row(children: [
              Expanded(child: Text(l10n.whoPlaysHint, style: TextStyle(color: muted, fontSize: 13))),
              TextButton(onPressed: () => context.go(Routes.players), child: Text(l10n.players)),
            ])
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 190,
                  child: TablePreview(
                    players: _players,
                    seatBuilder: (context, i) => _PreviewSeat(
                      label: _seats[i]?.player.name ?? '${i + 1}',
                      color: kPlayerColors[(_seats[i]?.player.colorIndex ?? i) % kPlayerColors.length],
                      selected: _swapFrom == i,
                      onTap: () => _tapPreviewSeat(i),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(l10n.tableLayoutHint, style: TextStyle(color: muted, fontSize: 13, height: 1.4))),
              ],
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < _players; i++) _SeatTile(
              index: i,
              seat: _seats[i],
              onTap: () => _pickSeat(i),
              onDeckTap: () => _pickDeck(i),
            ),
          ],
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
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.turnTracking),
            subtitle: Text(l10n.turnTrackingHint),
            value: _turnTracking,
            onChanged: (v) => setState(() => _turnTracking = v),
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

/// Posto nello schema del tavolo: nome sul colore del giocatore.
class _PreviewSeat extends StatelessWidget {
  const _PreviewSeat({required this.label, required this.color, required this.selected, required this.onTap});
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: color.withValues(alpha: selected ? 1 : 0.7),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 2.5),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ),
      );
}

/// Posto al tavolo nella configurazione: giocatore (o ospite) e mazzo.
class _SeatTile extends StatelessWidget {
  const _SeatTile({required this.index, required this.seat, required this.onTap, required this.onDeckTap});
  final int index;
  final ({Player player, PlayerDeck? deck})? seat;
  final VoidCallback onTap;
  final VoidCallback onDeckTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final s = seat;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: s == null
          ? CircleAvatar(
              backgroundColor: kPlayerColors[index % kPlayerColors.length],
              child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            )
          : PlayerAvatar.of(s.player, size: 40),
      title: Text(s?.player.name ?? l10n.guestPlayer),
      subtitle: Text(
        s == null ? l10n.tapToChoosePlayer : (s.deck?.name ?? l10n.noDeck),
        style: TextStyle(color: muted, fontSize: 13),
      ),
      trailing: s == null
          ? const Icon(Icons.person_add_alt_rounded)
          : GestureDetector(
              onTap: onDeckTap,
              child: s.deck == null
                  ? const SizedBox(width: 64, height: 44, child: Icon(Icons.style_outlined))
                  : PlayerDeckArt.of(s.deck!, width: 64, height: 44),
            ),
    );
  }
}
