import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/card_image.dart';
import '../../players/widgets/player_visuals.dart';
import '../model/counters.dart';
import '../model/game_state.dart';
import '../reactions/reaction_engine.dart';

/// Colori dei giocatori: toni saturi ma scuri, leggibili con testo bianco.
const List<Color> kPlayerColors = [
  Color(0xFF4B3A8C),
  Color(0xFF1E6B6B),
  Color(0xFF8C3A4B),
  Color(0xFF2E5C8A),
  Color(0xFF8A6A1E),
  Color(0xFF2E7040),
  Color(0xFF6B3A7A),
  Color(0xFF5A5F6B),
];

/// Callback del trascinamento dal ritratto del comandante (posizioni globali).
class CommanderDragCallbacks {
  const CommanderDragCallbacks({required this.onStart, required this.onUpdate, required this.onEnd});
  final void Function(Offset from) onStart;
  final ValueChanged<Offset> onUpdate;
  final VoidCallback onEnd;
}

/// Pannello di un giocatore: metà sinistra −, metà destra +; pressione prolungata ±5 ripetuta.
/// Con l'illustrazione del mazzo come sfondo, segna-turno e ritratto del comandante da
/// trascinare sul box di un avversario per assegnare i danni da comandante.
class PlayerPanel extends StatefulWidget {
  const PlayerPanel({
    super.key,
    required this.player,
    required this.defeated,
    required this.isMonarch,
    required this.hasInitiative,
    required this.commanderDamageEnabled,
    required this.onLifeChange,
    required this.onOpenDetails,
    this.turnTracking = false,
    this.isActive = false,
    this.noActivePlayer = false,
    this.turn = 0,
    this.onPassTurn,
    this.onStartTurn,
    this.drag,
    this.dropHighlight = false,
    this.reactionFace,
    this.reactionText,
    this.onDismissReaction,
  });

  final PlayerState player;
  final bool defeated;
  final bool isMonarch;
  final bool hasInitiative;
  final bool commanderDamageEnabled;
  final ValueChanged<int> onLifeChange;
  final VoidCallback onOpenDetails;

  final bool turnTracking;
  final bool isActive;

  /// Segna-turno attivo ma nessuno ha ancora iniziato.
  final bool noActivePlayer;
  final int turn;
  final VoidCallback? onPassTurn;
  final VoidCallback? onStartTurn;

  /// Trascinamento dei danni da comandante (null = disattivato).
  final CommanderDragCallbacks? drag;

  /// Un ritratto viene trascinato sopra questo pannello.
  final bool dropHighlight;

  /// Faccia di questo giocatore in una reazione e, se è lui a parlare, la frase.
  final Face? reactionFace;
  final String? reactionText;
  final VoidCallback? onDismissReaction;

  @override
  State<PlayerPanel> createState() => _PlayerPanelState();
}

class _PlayerPanelState extends State<PlayerPanel> {
  /// Variazione accumulata mostrata sopra i punti vita, azzerata dopo 1,5 s di inattività.
  int _pendingDelta = 0;
  Timer? _deltaTimer;
  Timer? _repeatTimer;

  @override
  void dispose() {
    _deltaTimer?.cancel();
    _repeatTimer?.cancel();
    super.dispose();
  }

  void _change(int delta) {
    HapticFeedback.lightImpact();
    widget.onLifeChange(delta);
    setState(() => _pendingDelta += delta);
    _deltaTimer?.cancel();
    _deltaTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _pendingDelta = 0);
    });
  }

  void _startRepeat(int delta) {
    HapticFeedback.mediumImpact();
    _change(delta);
    _repeatTimer?.cancel();
    _repeatTimer = Timer.periodic(const Duration(milliseconds: 450), (_) => _change(delta));
  }

  void _stopRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  Widget _half(int sign, IconData icon) => Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _change(sign),
          onLongPressStart: (_) => _startRepeat(5 * sign),
          onLongPressEnd: (_) => _stopRepeat(),
          onLongPressCancel: _stopRepeat,
          child: Align(
            alignment: sign < 0 ? const Alignment(-0.75, 0) : const Alignment(0.75, 0),
            child: Icon(icon, color: Colors.white.withValues(alpha: 0.35), size: 30),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = widget.player;
    final look = p.look;
    final base = kPlayerColors[p.colorIndex % kPlayerColors.length];
    final activeCounters = [
      for (final def in kPlayerCounters)
        if (p.counter(def.id) > 0) (def, p.counter(def.id)),
    ];
    final maxCommanderDamage = p.commanderDamage.values.fold(0, (m, v) => v > m ? v : m);
    final highlight = widget.dropHighlight || widget.isActive;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: widget.defeated ? Color.lerp(base, Colors.black, 0.65) : base,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: widget.dropHighlight
              ? Colors.white
              : widget.isActive
                  ? Colors.white.withValues(alpha: 0.85)
                  : Colors.transparent,
          width: highlight ? 3 : 0,
        ),
        boxShadow: highlight ? [BoxShadow(color: base.withValues(alpha: 0.8), blurRadius: 18)] : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Illustrazione del mazzo, scurita per leggere i punti vita.
          if (look.hasArt)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, c) => Opacity(
                  opacity: widget.defeated ? 0.25 : 1,
                  child: PlayerDeckArt(
                    scryfallUuid: look.artUuid,
                    partnerScryfallUuid: look.partnerArtUuid,
                    imageFile: look.artFile,
                    width: c.maxWidth,
                    height: c.maxHeight,
                    radius: 0,
                  ),
                ),
              ),
            ),
          if (look.hasArt)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.35),
                      Colors.black.withValues(alpha: 0.5),
                      Color.lerp(base, Colors.black, 0.3)!.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
            ),
          // Zone di tocco − / +
          Row(children: [_half(-1, Icons.remove_rounded), _half(1, Icons.add_rounded)]),
          // Punti vita al centro (non intercettano i tocchi)
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 28),
                child: FittedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 26,
                        child: AnimatedOpacity(
                          opacity: _pendingDelta == 0 ? 0 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            _pendingDelta > 0 ? '+$_pendingDelta' : '$_pendingDelta',
                            style: TextStyle(
                              color: _pendingDelta >= 0 ? const Color(0xFFB8F5C9) : const Color(0xFFFFC2C8),
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ).tabular,
                          ),
                        ),
                      ),
                      Text(
                        '${p.life}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 96,
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -2,
                          shadows: [Shadow(color: Colors.black54, blurRadius: 12)],
                        ).tabular,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.name,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Indicatori in alto: monarca, iniziativa, sconfitta
          Positioned(
            top: 10,
            left: 14,
            child: IgnorePointer(
              child: Row(children: [
                if (widget.isMonarch) const _Badge(icon: Icons.emoji_events_rounded, color: Color(0xFFF5C451)),
                if (widget.hasInitiative) const _Badge(icon: Icons.explore_rounded, color: Color(0xFF9AD0FF)),
                if (widget.defeated) const _Badge(icon: Icons.heart_broken_rounded, color: Colors.white),
              ]),
            ),
          ),
          // Segna-turno in alto al centro
          if (widget.turnTracking && !widget.defeated && (widget.isActive || widget.noActivePlayer))
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Center(
                child: _TurnPill(
                  label: widget.isActive ? '${l10n.turnN(widget.turn)} · ${l10n.endTurn}' : l10n.startTurn,
                  icon: widget.isActive ? Icons.skip_next_rounded : Icons.play_arrow_rounded,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    (widget.isActive ? widget.onPassTurn : widget.onStartTurn)?.call();
                  },
                ),
              ),
            ),
          // Ritratto del comandante da trascinare (danni da comandante)
          if (widget.drag != null && !widget.defeated)
            Positioned(top: 8, right: 10, child: _CommanderHandle(player: p, drag: widget.drag!)),
          // Contatori attivi e pulsante dettagli in basso
          Positioned(
            left: 10,
            right: 6,
            bottom: 6,
            child: Row(
              children: [
                Expanded(
                  child: IgnorePointer(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final (def, value) in activeCounters) _CounterChip(icon: def.icon, color: def.color, value: value),
                        if (widget.commanderDamageEnabled && maxCommanderDamage > 0)
                          _CounterChip(
                            icon: Icons.shield_outlined,
                            color: maxCommanderDamage >= kCommanderDamageLethal - 4 ? AppColors.negative : Colors.white,
                            value: maxCommanderDamage,
                          ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: widget.onOpenDetails,
                  icon: Icon(Icons.more_horiz_rounded, color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          // Reazione: nuvoletta con faccia e frase, dentro il box di chi parla.
          Positioned(
            left: 10,
            right: 10,
            bottom: 50,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween(begin: 0.85, end: 1.0).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutBack)),
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              ),
              child: widget.reactionFace == null
                  ? const SizedBox.shrink()
                  : Center(
                      key: ValueKey(widget.reactionFace),
                      child: GestureDetector(
                        onTap: widget.onDismissReaction,
                        child: _ReactionBubble(face: widget.reactionFace!, text: widget.reactionText, color: base),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ritratto rotondo (illustrazione del mazzo, foto o scudo) da trascinare su un avversario.
class _CommanderHandle extends StatelessWidget {
  const _CommanderHandle({required this.player, required this.drag});
  final PlayerState player;
  final CommanderDragCallbacks drag;

  static const double size = 46;

  Widget _face(BuildContext context) {
    final look = player.look;
    final Widget inner;
    if (look.artUuid != null) {
      inner = CardArt(scryfallUuid: look.artUuid!, width: size, height: size, radius: 0);
    } else if (look.artFile != null || look.photoFile != null) {
      inner = MediaImage(look.artFile ?? look.photoFile, cacheWidth: (size * 3).round());
    } else {
      inner = const ColoredBox(color: Colors.black26, child: Icon(Icons.shield_rounded, color: Colors.white, size: 22));
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 2),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8)],
      ),
      child: ClipOval(child: inner),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Draggable<int>(
      data: player.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Transform.translate(
        offset: const Offset(-size * 0.6, -size * 0.6),
        child: Transform.scale(scale: 1.2, child: _face(context)),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: _face(context)),
      onDragStarted: () {
        HapticFeedback.mediumImpact();
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) drag.onStart(box.localToGlobal(box.size.center(Offset.zero)));
      },
      onDragUpdate: (d) => drag.onUpdate(d.globalPosition),
      onDragEnd: (_) => drag.onEnd(),
      onDraggableCanceled: (_, _) => drag.onEnd(),
      child: _face(context),
    );
  }
}

class _TurnPill extends StatelessWidget {
  const _TurnPill({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.black.withValues(alpha: 0.45),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 9, 12, 9),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(width: 6),
              Icon(icon, color: Colors.white, size: 22),
            ]),
          ),
        ),
      );
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Icon(icon, color: color, size: 22),
      );
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({required this.icon, required this.color, required this.value});
  final IconData icon;
  final Color color;
  final int value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 3),
          Text('$value', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700).tabular),
        ]),
      );
}

/// Reazione minimal: faccia rotonda con anello colorato e, per chi parla, la frase.
class _ReactionBubble extends StatelessWidget {
  const _ReactionBubble({required this.face, required this.text, required this.color});
  final Face face;
  final String? text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = this.text?.trim() ?? '';
    const face = 60.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: face,
          height: face,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.9), blurRadius: 14)],
          ),
          child: ClipOval(
            child: this.face.imageFile != null
                ? MediaImage(this.face.imageFile, cacheWidth: 200)
                : FittedBox(child: PlayerAvatar.of(this.face.profile, size: face)),
          ),
        ),
        if (text.isNotEmpty) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.62),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(this.face.moment.icon, size: 11, color: Colors.white60),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        this.face.moment.label(l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, height: 1.25),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
