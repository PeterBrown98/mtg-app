import 'package:material_ui/material_ui.dart';

/// Stato vuoto centrato con icona e messaggio (usato per le sezioni non ancora sviluppate).
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 15, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
