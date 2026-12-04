import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/user/user_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/card_image.dart';
import '../../../shared/widgets/user_dialogs.dart';
import '../../deckbuilder/deck_providers.dart';
import '../data/media_store.dart';
import '../player_providers.dart';
import 'card_art_picker.dart';
import 'player_visuals.dart';

/// Nuovo mazzo del giocatore o modifica di uno esistente: nome e immagine
/// (carta del catalogo, eventuale partner, immagine caricata o mazzo dell'app).
Future<void> showPlayerDeckEditor(BuildContext context, {required int playerId, PlayerDeck? deck}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _PlayerDeckEditor(playerId: playerId, deck: deck),
    );

class _PlayerDeckEditor extends ConsumerStatefulWidget {
  const _PlayerDeckEditor({required this.playerId, this.deck});
  final int playerId;
  final PlayerDeck? deck;

  @override
  ConsumerState<_PlayerDeckEditor> createState() => _PlayerDeckEditorState();
}

class _PlayerDeckEditorState extends ConsumerState<_PlayerDeckEditor> {
  late final _name = TextEditingController(text: widget.deck?.name ?? '');
  late String? _uuid = widget.deck?.scryfallUuid;
  late String? _partner = widget.deck?.partnerScryfallUuid;
  late String? _imageFile = widget.deck?.imageFile;
  late int? _deckId = widget.deck?.deckId;

  /// Immagine caricata in questa sessione (eliminata se non si salva).
  String? _newImage;
  bool _saved = false;
  late final MediaStore _store;

  @override
  void initState() {
    super.initState();
    _store = ref.read(mediaStoreProvider);
  }

  @override
  void dispose() {
    _name.dispose();
    if (!_saved || _newImage != _imageFile) _store.delete([_newImage]);
    super.dispose();
  }

  void _setNameIfEmpty(String name) {
    if (_name.text.trim().isEmpty) _name.text = name;
  }

  Future<void> _pickCard({bool partner = false}) async {
    final art = await showCardArtPicker(context);
    if (art == null) return;
    setState(() {
      if (partner) {
        _partner = art.scryfallUuid;
      } else {
        _uuid = art.scryfallUuid;
        _setNameIfEmpty(art.name);
      }
      _imageFile = null;
    });
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1280, imageQuality: 85);
    if (picked == null) return;
    final name = await _store.import(picked.path, prefix: 'deck');
    await _store.delete([_newImage]);
    setState(() {
      _newImage = name;
      _imageFile = name;
      _uuid = null;
      _partner = null;
    });
  }

  Future<void> _pickAppDeck() async {
    final l10n = context.l10n;
    final db = ref.read(userDatabaseProvider);
    final decks = await db.watchDecks().first;
    if (!mounted) return;
    final summaries = ref.read(deckSummariesProvider).value ?? const {};
    final chosen = await showModalBottomSheet<Deck>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => decks.isEmpty
          ? Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noDecksYet))
          : ListView(
              shrinkWrap: true,
              children: [
                for (final d in decks)
                  ListTile(
                    leading: summaries[d.id]?.coverUuid == null && d.coverScryfallUuid == null
                        ? const SizedBox(width: 64, child: Icon(Icons.style_outlined))
                        : CardArt(scryfallUuid: d.coverScryfallUuid ?? summaries[d.id]!.coverUuid!, width: 64, height: 46),
                    title: Text(d.name),
                    subtitle: Text(deckFormatName(context, d.format)),
                    onTap: () => Navigator.pop(context, d),
                  ),
              ],
            ),
    );
    if (chosen == null) return;
    final commanders = await db.deckCommanders(chosen.id);
    final cover = chosen.coverScryfallUuid ?? summaries[chosen.id]?.coverUuid;
    setState(() {
      _deckId = chosen.id;
      _setNameIfEmpty(chosen.name);
      _imageFile = null;
      _uuid = commanders.firstOrNull?.scryfallUuid ?? cover;
      _partner = commanders.length > 1 ? commanders[1].scryfallUuid : null;
    });
  }

  Future<void> _save() async {
    final db = ref.read(userDatabaseProvider);
    final name = _name.text.trim();
    final values = PlayerDecksCompanion(
      name: Value(name),
      scryfallUuid: Value(_uuid),
      partnerScryfallUuid: Value(_uuid == null ? null : _partner),
      imageFile: Value(_imageFile),
      deckId: Value(_deckId),
    );
    if (widget.deck == null) {
      await db.addPlayerDeck(values.copyWith(playerId: Value(widget.playerId)));
    } else {
      await db.updatePlayerDeck(widget.deck!.id, values);
      final old = widget.deck!.imageFile;
      if (old != null && old != _imageFile) await _store.delete([old]);
    }
    _saved = true;
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, context.l10n.deletePlayerDeckConfirm(widget.deck!.name))) return;
    final file = await ref.read(userDatabaseProvider).deletePlayerDeck(widget.deck!.id);
    await _store.delete([file]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final linkedDeck = _deckId == null ? null : ref.watch(deckProvider(_deckId!)).value;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) => PlayerDeckArt(
              scryfallUuid: _uuid,
              partnerScryfallUuid: _partner,
              imageFile: _imageFile,
              width: c.maxWidth,
              height: c.maxWidth * 0.5,
              radius: 14,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.deckName),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.search_rounded, size: 18),
                label: Text(l10n.pickCardArt),
                onPressed: _pickCard,
              ),
              if (_uuid != null)
                _partner == null
                    ? ActionChip(
                        avatar: const Icon(Icons.group_add_outlined, size: 18),
                        label: Text(l10n.addPartner),
                        onPressed: () => _pickCard(partner: true),
                      )
                    : InputChip(
                        avatar: const Icon(Icons.group_outlined, size: 18),
                        label: Text(l10n.partner),
                        onDeleted: () => setState(() => _partner = null),
                      ),
              ActionChip(
                avatar: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text(l10n.fromGallery),
                onPressed: _pickImage,
              ),
              ActionChip(
                avatar: const Icon(Icons.style_outlined, size: 18),
                label: Text(l10n.fromMyDecks),
                onPressed: _pickAppDeck,
              ),
            ],
          ),
          if (linkedDeck != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(children: [
                Icon(Icons.link_rounded, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(l10n.linkedToDeck(linkedDeck.name), style: TextStyle(color: scheme.onSurfaceVariant)),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => setState(() => _deckId = null),
                ),
              ]),
            ),
          const SizedBox(height: 20),
          Row(children: [
            if (widget.deck != null)
              IconButton(
                tooltip: l10n.delete,
                color: scheme.error,
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            const Spacer(),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            const SizedBox(width: 8),
            FilledButton(onPressed: _name.text.trim().isEmpty ? null : _save, child: Text(l10n.save)),
          ]),
        ],
      ),
    );
  }
}
