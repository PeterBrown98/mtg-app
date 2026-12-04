import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';

class MtgSite {
  const MtgSite(this.name, this.url, this.color, this.description);
  final String name;
  final String url;
  final Color color;
  final String Function(AppLocalizations l10n) description;
}

final List<MtgSite> kMtgSites = [
  MtgSite('EDHREC', 'https://edhrec.com', const Color(0xFF3B6FD8), (l) => l.siteEdhrec),
  MtgSite('Moxfield', 'https://www.moxfield.com', const Color(0xFF8A4FD8), (l) => l.siteMoxfield),
  MtgSite('Archidekt', 'https://archidekt.com', const Color(0xFF1F9E8C), (l) => l.siteArchidekt),
  MtgSite('MTGGoldfish', 'https://www.mtggoldfish.com', const Color(0xFFD89B1F), (l) => l.siteGoldfish),
  MtgSite('Cardmarket', 'https://www.cardmarket.com/it/Magic', const Color(0xFF1E5FA8), (l) => l.siteCardmarket),
  MtgSite('CardTrader', 'https://www.cardtrader.com/it', const Color(0xFF2E9E5B), (l) => l.siteCardtrader),
  MtgSite('Scryfall', 'https://scryfall.com', const Color(0xFF6B5BA8), (l) => l.siteScryfall),
];

/// Griglia di accesso rapido ai siti MTG, aperti nel browser integrato.
class WebHubScreen extends StatelessWidget {
  const WebHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreWebHub)),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
        ),
        itemCount: kMtgSites.length,
        itemBuilder: (context, i) {
          final site = kMtgSites[i];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push(Routes.browse(Uri.parse(site.url))),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: site.color, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        site.name[0],
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Spacer(),
                    Text(site.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(site.description(l10n), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: muted, fontSize: 12)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
