import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../shared/widgets/placeholder_view.dart';

/// Segnapunti partita (Fase 4).
class LifetapScreen extends StatelessWidget {
  const LifetapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navLifetap)),
      body: PlaceholderView(icon: Icons.favorite_outline_rounded, message: l10n.lifetapComingSoon),
    );
  }
}
