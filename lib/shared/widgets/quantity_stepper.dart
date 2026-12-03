import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Selettore compatto − N + (a zero il chiamante decide se rimuovere la riga).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({super.key, required this.quantity, required this.onChanged, this.min = 0});

  final int quantity;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget button(IconData icon, int delta) => SizedBox(
          width: 34,
          height: 34,
          child: IconButton(
            padding: EdgeInsets.zero,
            iconSize: 18,
            onPressed: quantity + delta < min
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onChanged(quantity + delta);
                  },
            icon: Icon(icon),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove_rounded, -1),
          SizedBox(
            width: 24,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600).tabular,
            ),
          ),
          button(Icons.add_rounded, 1),
        ],
      ),
    );
  }
}
