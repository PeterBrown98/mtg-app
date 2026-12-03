import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/database/catalog/catalog_constants.dart';
import '../../core/database/user/user_database.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/scryfall/scryfall_links.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/card_image.dart';
import '../../shared/widgets/mana_symbols.dart';
import 'data/card_detail.dart';
import 'search_labels.dart';
import 'search_providers.dart';

final _ownedProvider = StreamProvider.autoDispose.family<OwnedCount, (ListKind, String, String)>(
  (ref, key) => ref
      .watch(userDatabaseProvider)
      .watchOwned(key.$1, oracleUuid: key.$2, scryfallUuid: key.$3),
);

class CardDetailScreen extends ConsumerStatefulWidget {
  const CardDetailScreen({super.key, required this.oracleId, this.initialPrintingId});

  final int oracleId;
  final int? initialPrintingId;

  @override
  ConsumerState<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends ConsumerState<CardDetailScreen> {
  late int? _printingId = widget.initialPrintingId;

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(cardDetailProvider(widget.oracleId));
    return Scaffold(
      appBar: AppBar(),
      body: switch (detail) {
        AsyncData(:final value) => _DetailBody(
            detail: value,
            selected: value.printingById(_printingId),
            onSelectPrinting: (id) {
              HapticFeedback.selectionClick();
              setState(() => _printingId = id);
            },
          ),
        AsyncError(:final error) => Center(child: Text('$error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.detail, required this.selected, required this.onSelectPrinting});

  final CardDetail detail;
  final PrintingWithSet selected;
  final ValueChanged<int> onSelectPrinting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    final card = detail.card;
    final tr = italian ? detail.translation : null;
    final printing = selected.printing;
    final displayName = tr?.name ?? card.name;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: _FlippableCardImage(
                key: ValueKey(printing.id),
                scryfallUuid: printing.scryfallUuid,
                name: displayName,
                hasBack: printing.hasBackImage == 1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      displayName,
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
                    ),
                  ),
                  if (detail.faces.isEmpty) ...[
                    const SizedBox(width: 12),
                    Padding(padding: const EdgeInsets.only(top: 6), child: ManaCost(card.manaCost, size: 20)),
                  ],
                ],
              ),
              if (tr != null && tr.name != card.name)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(card.name, style: TextStyle(color: muted)),
                ),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                if (card.isGameChanger == 1) _Tag(l10n.gameChanger),
                if (card.isReserved == 1) _Tag(l10n.reservedList),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (detail.faces.isEmpty)
          _RulesBox(
            typeLine: tr?.typeLine ?? card.typeLine,
            text: tr?.text$ ?? card.oracleText,
            power: card.power,
            toughness: card.toughness,
            loyalty: card.loyalty,
            defense: card.defense,
          )
        else
          for (final f in detail.faces)
            _RulesBox(
              title: (italian ? f.translation?.name : null) ?? f.face.name,
              manaCost: f.face.manaCost,
              typeLine: (italian ? f.translation?.typeLine : null) ?? f.face.typeLine ?? '',
              text: (italian ? f.translation?.text$ : null) ?? f.face.oracleText,
              power: f.face.power,
              toughness: f.face.toughness,
              loyalty: f.face.loyalty,
              defense: f.face.defense,
            ),
        if (printing.artist != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
            child: Text(l10n.detailArtist(printing.artist!), style: TextStyle(color: muted, fontSize: 12)),
          ),
        _PricesAndActions(detail: detail, selected: selected),
        _SectionTitle(l10n.detailLegality),
        _Legalities(legalMask: card.legalMask, restrictedMask: card.restrictedMask),
        _SectionTitle(l10n.detailPrints(detail.printings.length)),
        for (final p in detail.printings)
          _PrintingRow(
            printing: p,
            selected: p.printing.id == printing.id,
            onTap: () => onSelectPrinting(p.printing.id),
          ),
      ],
    );
  }
}

/// Immagine con animazione di rotazione 3D per le carte bifronte.
class _FlippableCardImage extends StatefulWidget {
  const _FlippableCardImage({super.key, required this.scryfallUuid, required this.name, required this.hasBack});

  final String scryfallUuid;
  final String name;
  final bool hasBack;

  @override
  State<_FlippableCardImage> createState() => _FlippableCardImageState();
}

class _FlippableCardImageState extends State<_FlippableCardImage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  late final Animation<double> _angle = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    HapticFeedback.lightImpact();
    _controller.isCompleted || _controller.velocity > 0 ? _controller.reverse() : _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final front = CardImage(scryfallUuid: widget.scryfallUuid, name: widget.name, size: ScryfallImageSize.large);
    if (!widget.hasBack) return front;

    final back = CardImage(
      scryfallUuid: widget.scryfallUuid,
      name: widget.name,
      size: ScryfallImageSize.large,
      back: true,
    );
    return GestureDetector(
      onTap: _flip,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _angle,
            builder: (context, _) {
              final angle = _angle.value * math.pi;
              final showBack = angle > math.pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: showBack
                    ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: back)
                    : front,
              );
            },
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: IconButton.filled(
              tooltip: context.l10n.flipCard,
              style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.7)),
              onPressed: _flip,
              icon: const Icon(Icons.flip_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesBox extends StatelessWidget {
  const _RulesBox({
    required this.typeLine,
    required this.text,
    this.title,
    this.manaCost,
    this.power,
    this.toughness,
    this.loyalty,
    this.defense,
  });

  final String? title;
  final String? manaCost;
  final String typeLine;
  final String? text;
  final String? power;
  final String? toughness;
  final String? loyalty;
  final String? defense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final stats = power != null && toughness != null
        ? '$power/$toughness'
        : loyalty != null
            ? l10n.loyalty(loyalty!)
            : defense != null
                ? l10n.defense(defense!)
                : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(title!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                      ManaCost(manaCost, size: 17),
                    ],
                  ),
                ),
              Text(typeLine, style: TextStyle(color: muted, fontWeight: FontWeight.w500)),
              if (text != null && text!.isNotEmpty) ...[
                const SizedBox(height: 10),
                OracleText(text!, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45, fontSize: 15)),
              ],
              if (stats != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(stats, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16).tabular),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PricesAndActions extends ConsumerWidget {
  const _PricesAndActions({required this.detail, required this.selected});

  final CardDetail detail;
  final PrintingWithSet selected;

  Future<void> _open(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.openLinkFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context);
    final p = selected.printing;
    final card = detail.card;
    final ref_ = CardRef(
      scryfallUuid: p.scryfallUuid,
      oracleUuid: card.oracleUuid,
      setCode: p.setCode,
      collectorNumber: p.collectorNumber,
    );
    final owned = ref.watch(_ownedProvider((ListKind.collection, card.oracleUuid, p.scryfallUuid))).value ??
        OwnedCount.zero;
    final wished = ref.watch(_ownedProvider((ListKind.wishlist, card.oracleUuid, p.scryfallUuid))).value ??
        OwnedCount.zero;

    Future<void> add(ListKind kind, String message) async {
      HapticFeedback.mediumImpact();
      await ref.read(userDatabaseProvider).addOneToSystemList(kind, ref_);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 1)));
      }
    }

    Widget price(String label, int? cents) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: muted, fontSize: 12)),
              const SizedBox(height: 2),
              Text(
                formatEuro(cents, locale),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700).tabular,
              ),
            ],
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${selected.setName} · #${p.collectorNumber}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Row(children: [
                price(l10n.priceNonFoil, p.priceEurCents),
                price(l10n.priceFoil, p.priceEurFoilCents),
              ]),
              const SizedBox(height: 14),
              Text(
                [
                  l10n.detailOwned(owned.total),
                  if (owned.total > 0) l10n.detailOwnedExact(owned.exact),
                  if (wished.total > 0) l10n.detailInWishlist(wished.total),
                ].join(' · '),
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => add(ListKind.collection, l10n.addedToCollection),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(l10n.addCollection),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => add(ListKind.wishlist, l10n.addedToWishlist),
                      icon: const Icon(Icons.star_outline_rounded, size: 18),
                      label: Text(l10n.addWishlist),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: l10n.addToDeckSoon,
                    child: IconButton.outlined(
                      onPressed: null,
                      icon: const Icon(Icons.style_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _open(context, edhrecCardUri(card.name)),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('EDHREC'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _open(
                        context,
                        cardmarketUri(cardmarketId: p.cardmarketId, cardName: card.name),
                      ),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Cardmarket'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legalities extends StatelessWidget {
  const _Legalities({required this.legalMask, required this.restrictedMask});

  final int legalMask;
  final int restrictedMask;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final format in kMainFormats)
            Builder(builder: (context) {
              final bit = formatBit(format);
              final (label, color) = restrictedMask & bit != 0
                  ? (l10n.legalityRestricted, AppColors.warning)
                  : legalMask & bit != 0
                      ? (l10n.legalityLegal, AppColors.positive)
                      : (l10n.legalityNotLegal, muted);
              return Container(
                width: (MediaQuery.sizeOf(context).width - 40) / 2,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(kFormatLabels[format]!, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _PrintingRow extends StatelessWidget {
  const _PrintingRow({required this.printing, required this.selected, required this.onTap});

  final PrintingWithSet printing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final p = printing.printing;
    final year = DateTime.tryParse(p.releasedAt ?? '')?.year;
    final subtitle = [
      p.setCode.toUpperCase(),
      '#${p.collectorNumber}',
      l10n.rarityName(p.rarity),
      ?year?.toString(),
      if (p.lang != 'en') p.lang.toUpperCase(),
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? scheme.primary.withValues(alpha: 0.10) : null,
          border: Border(left: BorderSide(color: selected ? scheme.primary : Colors.transparent, width: 3)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(printing.setName, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatEuro(p.priceEurCents, locale),
                  style: const TextStyle(fontWeight: FontWeight.w600).tabular,
                ),
                if (p.priceEurFoilCents != null)
                  Text(
                    '${l10n.priceFoil} ${formatEuro(p.priceEurFoilCents, locale)}',
                    style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12).tabular,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(color: scheme.primary, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
