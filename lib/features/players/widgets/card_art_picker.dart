import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/settings/settings.dart';
import '../../../shared/widgets/card_image.dart';
import '../../cards_search/data/search_query.dart';
import '../../cards_search/search_providers.dart';
import '../../deckbuilder/widgets/deck_card_sheet.dart';

/// Carta scelta per l'immagine di un mazzo: stampa e nome mostrato.
typedef PickedArt = ({String scryfallUuid, String name});

/// Ricerca di una carta nel catalogo per usarne l'illustrazione (tap = stampa di default,
/// icona a destra = scelta tra tutte le stampe).
Future<PickedArt?> showCardArtPicker(BuildContext context) => showModalBottomSheet<PickedArt>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const FractionallySizedBox(heightFactor: 0.92, child: _CardArtPicker()),
    );

class _CardArtPicker extends ConsumerStatefulWidget {
  const _CardArtPicker();

  @override
  ConsumerState<_CardArtPicker> createState() => _CardArtPickerState();
}

class _CardArtPickerState extends ConsumerState<_CardArtPicker> {
  String _text = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final italian = ref.watch(settingsProvider).cardLanguage == AppLanguage.it;
    final page = _text.trim().isEmpty
        ? const []
        : ref.watch(searchPageProvider(SearchQuery(text: _text, italian: italian), 0)).value ?? const [];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            autofocus: true,
            decoration: InputDecoration(hintText: l10n.searchHint, prefixIcon: const Icon(Icons.search_rounded)),
            onChanged: (v) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 80), () => setState(() => _text = v));
            },
          ),
        ),
        Expanded(
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: page.length,
            itemBuilder: (context, i) {
              final card = page[i];
              final name = card.displayName(italian: italian);
              return ListTile(
                leading: CardArt(scryfallUuid: card.scryfallUuid, width: 64, height: 46),
                title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(card.typeLine, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.pop(context, (scryfallUuid: card.scryfallUuid, name: name)),
                trailing: IconButton(
                  tooltip: l10n.changePrinting,
                  icon: const Icon(Icons.collections_outlined),
                  onPressed: () async {
                    final printing = await showPrintingPicker(context, oracleId: card.oracleId, currentUuid: '');
                    if (printing != null && context.mounted) {
                      Navigator.pop(context, (scryfallUuid: printing.scryfallUuid, name: name));
                    }
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
