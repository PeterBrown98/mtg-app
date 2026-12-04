import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../players/data/moments.dart';
import '../../players/player_providers.dart';
import '../game_controller.dart';
import '../model/game_state.dart';
import 'reaction_engine.dart';
import 'reaction_settings.dart';

/// Reazione mostrata in questo momento (facce nei box dei coinvolti); null = nessuna.
final currentReactionProvider = NotifierProvider<CurrentReaction, Reaction?>(CurrentReaction.new);

class CurrentReaction extends Notifier<Reaction?> {
  @override
  Reaction? build() => null;

  void show(Reaction r) => state = r;

  /// Chiude la reazione (anche con un tocco sulla nuvoletta) e ferma la voce.
  void dismiss() {
    if (state == null) return;
    state = null;
    ref.read(voiceProvider).stop();
  }
}

/// Osserva la partita e decide le reazioni (una alla volta, con probabilità e pausa
/// minima). Non disegna nulla: le facce compaiono dentro i box dei giocatori.
class ReactionLayer extends ConsumerStatefulWidget {
  const ReactionLayer({super.key});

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

  /// Attesa dopo l'ultima variazione prima di valutare il colpo (es. 4 tocchi di fila).
  static const _settleDelay = Duration(milliseconds: 2000);

  GameState? _settleStart;
  Timer? _settleTimer;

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
      _fire([for (final p in game.players) Actor(p.id, Moment.gameStart)]);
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
    _settleTimer = Timer(_settleDelay, () {
      final start = _settleStart;
      final now = ref.read(gameProvider);
      _settleStart = null;
      if (start == null || now == null || start.startedAt != now.startedAt) return;
      final threshold = ref.read(reactionSettingsProvider).thresholdFor(now.startingLife);
      _fire(_detector.settled(start, now, nearDeathThreshold: threshold));
    });
  }

  void _fire(List<Actor> actors) {
    if (actors.isEmpty || _seats.isEmpty || ref.read(reactionsMutedProvider)) return;
    final reaction = _picker.pick(
      actors,
      _seats,
      ref.read(reactionSettingsProvider),
      now: DateTime.now(),
      busy: ref.read(currentReactionProvider) != null,
    );
    if (reaction != null) _show(reaction);
  }

  Future<void> _show(Reaction r) async {
    final current = ref.read(currentReactionProvider.notifier);
    HapticFeedback.mediumImpact();
    current.show(r);
    final started = DateTime.now();
    final phrase = r.phrase;
    final speaker = r.speakerFace;
    if (phrase != null && speaker != null) {
      try {
        await playPhrase(ref, speaker.profile, text: phrase.body, audioFile: phrase.file);
      } catch (_) {
        // Voce non disponibile: resta la nuvoletta con la frase scritta.
      }
    }
    final shown = DateTime.now().difference(started);
    const minimum = Duration(milliseconds: 2600);
    await Future<void>.delayed(shown < minimum ? minimum - shown : const Duration(milliseconds: 600));
    if (mounted && identical(ref.read(currentReactionProvider), r)) current.dismiss();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
