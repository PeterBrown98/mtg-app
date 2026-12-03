import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';

/// Hub delle sezioni secondarie: trend, siti MTG, impostazioni.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget soon() => Text(l10n.comingSoon, style: TextStyle(color: muted, fontSize: 13));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.trending_up_rounded),
            title: Text(l10n.moreTrends),
            trailing: soon(),
          ),
          ListTile(
            leading: const Icon(Icons.public_rounded),
            title: Text(l10n.moreWebHub),
            trailing: soon(),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.moreSettings),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.go(Routes.settings),
          ),
        ],
      ),
    );
  }
}
