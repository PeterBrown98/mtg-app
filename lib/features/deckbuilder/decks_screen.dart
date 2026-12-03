import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../shared/widgets/placeholder_view.dart';

/// Elenco mazzi (Fase 3).
class DecksScreen extends StatelessWidget {
  const DecksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navDecks)),
      body: PlaceholderView(icon: Icons.style_outlined, message: l10n.decksEmpty),
    );
  }
}
