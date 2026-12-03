import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/scryfall/scryfall_links.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/card_image.dart';
import '../../../shared/widgets/mana_symbols.dart';
import '../data/card_search_repository.dart';

/// Carta nella griglia: immagine con prezzo in sovraimpressione.
class CardGridTile extends StatelessWidget {
  const CardGridTile({super.key, required this.card, required this.italian, required this.onTap, this.onLongPress});

  final CardSummary card;
  final bool italian;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final price = card.displayPriceCents;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        children: [
          CardImage(scryfallUuid: card.scryfallUuid, name: card.displayName(italian: italian)),
          if (price != null)
            Positioned(
              right: 5,
              bottom: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  child: Text(
                    formatEuro(price, Localizations.localeOf(context)),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ).tabular,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carta nella lista: miniatura, nome, tipo, costo e prezzo.
class CardListTile extends StatelessWidget {
  const CardListTile({super.key, required this.card, required this.italian, required this.onTap, this.onLongPress});

  final CardSummary card;
  final bool italian;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 46,
              child: CardImage(
                scryfallUuid: card.scryfallUuid,
                name: '',
                size: ScryfallImageSize.small,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.displayName(italian: italian),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    card.typeLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ManaCost(card.manaCost, size: 15),
                const SizedBox(height: 4),
                Text(
                  formatEuro(card.displayPriceCents, Localizations.localeOf(context)),
                  style: TextStyle(color: muted, fontSize: 13, fontWeight: FontWeight.w500).tabular,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
