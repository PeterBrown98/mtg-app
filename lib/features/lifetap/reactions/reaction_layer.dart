import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../players/data/moments.dart';
import '../../players/player_providers.dart';
import '../../players/widgets/player_visuals.dart';
import '../game_controller.dart';
import '../model/game_state.dart';
import 'reaction_engine.dart';
import 'reaction_settings.dart';

/// Livello sopra il tavolo che osserva la partita, decide le reazioni (una alla volta,
/// con probabilità e pausa minima) e mostra faccia + frase mentre parte la voce.
class ReactionLayer extends ConsumerStatefulWidget {
  const ReactionLayer({super.key, required this.quarterTurns});

  /// Rotazione del box di ogni posto: la reazione è orientata verso chi la "dice".
  final Map<int, int> quarterTurns;

  @override
  ConsumerState<ReactionLayer> createState() => _ReactionLayerState();
}

class _ReactionLayerState extends ConsumerState<ReactionLayer> {
  /// Partite già "presentate" (inizio partita), per non ripetere riaprendo la schermata.
  static final _greeted = <DateTime>{};

  final _detector = GameEventDetector();
  final _picker = ReactionPicker(Random());
  Map<int, SeatContent> _seats = const {};
  ProviderSubscription<GameState?>? _sub;

  GameState? _settleStart;
  Timer? _settleTimer;

  Reaction? _current;
  int _token = 0;

  @override
  void initState() {
    super.initState();
    _sub = ref.listenManual(gameProvider, _onGame);
    _load();
  }

  @override
  void dispose() {
    _sub?.close();
    _settleTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final game = ref.read(gameProvider);
    if (game == null) return;
    final db = ref.read(userDatabaseProvider);
    final bySeat = {
      for (final p in game.players)
        if (p.look.profileId != null) p.id: p.look.profileId!,
    };
    if (bySeat.isEmpty) return;
    final profiles = await db.playersByIds(bySeat.values);
    final media = await db.mediaOfPlayers(bySeat.values);
    if (!mounted) return;
    _seats = {
      for (final MapEntry(key: seat, value: profileId) in bySeat.entries)
        if (profiles.where((p) => p.id == profileId).firstOrNull case final profile?)
          seat: SeatContent(profile: profile, media: media.where((m) => m.playerId == profileId).toList()),
    };
    // Presentazione a inizio partita.
    final started = game.startedAt;
    if (started != null && game.turn <= 1 && DateTime.now().difference(started).inSeconds < 20 && _greeted.add(started)) {
      _fire([Occurrence([for (final p in game.players) (p.id, Moment.gameStart)])]);
    }
  }

  void _onGame(GameState? prev, GameState? next) {
    if (prev == null || next == null) return;
    if (prev.startedAt != next.startedAt) {
      // Partita ricominciata.
      _detector.reset();
      _settleStart = null;
      return;
    }
    if (ref.read(gameProvider.notifier).lastActionWasUndo) {
      _settleStart = null;
      _settleTimer?.cancel();
      return;
    }
    _fire(_detector.immediate(prev, next));
    _settleStart ??= prev;
    _settleTimer?.cancel();
    _settleTimer = Timer(const Duration(milliseconds: 1600), () {
      final start = _settleStart;
      final now = ref.read(gameProvider);
      _settleStart = null;
      if (start == null || now == null || start.startedAt != now.startedAt) return;
      final threshold = ref.read(reactionSettingsProvider).thresholdFor(now.startingLife);
      _fire(_detector.settled(start, now, nearDeathThreshold: threshold));
    });
  }

  void _fire(List<Occurrence> occurrences) {
    if (occurrences.isEmpty || _seats.isEmpty || ref.read(reactionsMutedProvider)) return;
    final reaction = _picker.pick(
      occurrences,
      _seats,
      ref.read(reactionSettingsProvider),
      now: DateTime.now(),
      busy: _current != null,
    );
    if (reaction != null) _show(reaction);
  }

  Future<void> _show(Reaction r) async {
    final token = ++_token;
    HapticFeedback.heavyImpact();
    setState(() => _current = r);
    final started = DateTime.now();
    final phrase = r.phrase;
    if (phrase != null) {
      try {
        await playPhrase(ref, r.profile, text: phrase.body, audioFile: phrase.file);
      } catch (_) {
        // Voce non disponibile: resta l'immagine con la frase scritta.
      }
    }
    final shown = DateTime.now().difference(started);
    const minimum = Duration(milliseconds: 2600);
    await Future<void>.delayed(shown < minimum ? minimum - shown : const Duration(milliseconds: 700));
    if (mounted && token == _token) setState(() => _current = null);
  }

  void _dismiss() {
    _token++;
    ref.read(voiceProvider).stop();
    setState(() => _current = null);
  }

  @override
  Widget build(BuildContext context) {
    final r = _current;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: r == null
          ? const SizedBox.shrink(key: ValueKey(-1))
          : GestureDetector(
              key: ValueKey(_token),
              behavior: HitTestBehavior.opaque,
              onTap: _dismiss,
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.55),
                child: Center(
                  child: RotatedBox(
                    quarterTurns: widget.quarterTurns[r.seat] ?? 0,
                    child: _ReactionCard(reaction: r),
                  ),
                ),
              ),
            ),
    );
  }
}

class _ReactionCard extends StatelessWidget {
  const _ReactionCard({required this.reaction});
  final Reaction reaction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = reaction.profile;
    final text = reaction.phrase?.body?.trim() ?? '';
    final color = playerColor(profile.colorIndex);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.rotate(
        angle: (1 - t) * -0.35,
        child: Transform.scale(scale: 0.4 + 0.6 * t, child: child),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: color, width: 4),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 30)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: reaction.imageFile != null
                    ? MediaImage(reaction.imageFile, cacheWidth: 600)
                    : FittedBox(child: PlayerAvatar.of(profile, size: 210)),
              ),
            ),
            const SizedBox(height: 14),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(reaction.moment.icon, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text(
                '${profile.name} · ${reaction.moment.label(l10n)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ]),
            if (text.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '“$text”',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700, height: 1.2),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
