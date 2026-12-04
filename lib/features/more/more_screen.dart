import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';

/// Hub delle sezioni secondarie: giocatori, trend, siti MTG, scanner, impostazioni.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    Widget tile(IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle, style: TextStyle(color: muted, fontSize: 13)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        children: [
          tile(Icons.groups_rounded, l10n.players, l10n.playersHint, () => context.go(Routes.players)),
          tile(Icons.trending_up_rounded, l10n.moreTrends, l10n.moreTrendsHint, () => context.go(Routes.trends)),
          tile(Icons.public_rounded, l10n.moreWebHub, l10n.moreWebHubHint, () => context.go(Routes.webHub)),
          tile(Icons.document_scanner_outlined, l10n.scanner, l10n.scannerHint, () => context.push(Routes.scanner)),
          const Divider(),
          tile(Icons.settings_outlined, l10n.moreSettings, l10n.moreSettingsHint, () => context.go(Routes.settings)),
        ],
      ),
    );
  }
}
