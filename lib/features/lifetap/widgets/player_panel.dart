import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../model/counters.dart';
import '../model/game_state.dart';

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

/// Pannello di un giocatore: metà sinistra −, metà destra +; pressione prolungata ±5 ripetuta.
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
  });

  final PlayerState player;
  final bool defeated;
  final bool isMonarch;
  final bool hasInitiative;
  final bool commanderDamageEnabled;
  final ValueChanged<int> onLifeChange;
  final VoidCallback onOpenDetails;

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
    final p = widget.player;
    final base = kPlayerColors[p.colorIndex % kPlayerColors.length];
    final activeCounters = [
      for (final def in kPlayerCounters)
        if (p.counter(def.id) > 0) (def, p.counter(def.id)),
    ];
    final maxCommanderDamage = p.commanderDamage.values.fold(0, (m, v) => v > m ? v : m);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: widget.defeated ? Color.lerp(base, Colors.black, 0.65) : base,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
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
                        ).tabular,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.name,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 16, fontWeight: FontWeight.w600),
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
        ],
      ),
    );
  }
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
