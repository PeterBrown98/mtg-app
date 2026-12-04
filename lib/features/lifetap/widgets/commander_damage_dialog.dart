import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../model/game_state.dart';
import 'player_panel.dart';

/// Dopo il trascinamento: quanti danni da comandante infligge [source] a [target].
/// Ritorna il numero di danni (null se annullato).
Future<int?> showCommanderDamageDialog(BuildContext context, {required PlayerState source, required PlayerState target}) =>
    showDialog<int>(
      context: context,
      builder: (_) => _CommanderDamageDialog(source: source, target: target),
    );

class _CommanderDamageDialog extends StatefulWidget {
  const _CommanderDamageDialog({required this.source, required this.target});
  final PlayerState source;
  final PlayerState target;

  @override
  State<_CommanderDamageDialog> createState() => _CommanderDamageDialogState();
}

class _CommanderDamageDialogState extends State<_CommanderDamageDialog> {
  int _damage = 0;

  void _set(int v) {
    HapticFeedback.selectionClick();
    setState(() => _damage = v.clamp(0, 99));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final already = widget.target.commanderDamage[widget.source.id] ?? 0;
    final total = already + _damage;
    Color colorOf(PlayerState p) => kPlayerColors[p.colorIndex % kPlayerColors.length];

    Widget name(PlayerState p) => Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: colorOf(p), borderRadius: BorderRadius.circular(10)),
            child: Text(p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        );

    return AlertDialog(
      title: Text(l10n.commanderDamage, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            name(widget.source),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward_rounded)),
            name(widget.target),
          ]),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton.filledTonal(onPressed: () => _set(_damage - 1), icon: const Icon(Icons.remove_rounded)),
            SizedBox(
              width: 96,
              child: Text('$_damage',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w700).tabular),
            ),
            IconButton.filledTonal(onPressed: () => _set(_damage + 1), icon: const Icon(Icons.add_rounded)),
          ]),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var v = 1; v <= 10; v++)
                ChoiceChip(label: Text('$v'), selected: _damage == v, onSelected: (_) => _set(v)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.commanderDamageTotal(total, kCommanderDamageLethal),
            style: TextStyle(
              color: total >= kCommanderDamageLethal ? scheme.error : scheme.onSurfaceVariant,
              fontWeight: total >= kCommanderDamageLethal ? FontWeight.w700 : FontWeight.w400,
            ).tabular,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: _damage == 0 ? null : () => Navigator.pop(context, _damage),
          child: Text(l10n.dealDamage),
        ),
      ],
    );
  }
}
