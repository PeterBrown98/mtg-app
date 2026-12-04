import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/user/user_database.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../shared/widgets/placeholder_view.dart';
import '../../shared/widgets/user_dialogs.dart';
import '../lifetap/widgets/player_panel.dart';
import 'data/moments.dart';
import 'player_providers.dart';
import 'widgets/phrase_editor.dart';
import 'widgets/player_deck_editor.dart';
import 'widgets/player_visuals.dart';
import 'widgets/voice_picker.dart';

/// Scheda di un giocatore: foto, nome, colore, voce; mazzi, immagini e frasi.
class PlayerDetailScreen extends ConsumerStatefulWidget {
  const PlayerDetailScreen({super.key, required this.playerId});
  final int playerId;

  @override
  ConsumerState<PlayerDetailScreen> createState() => _PlayerDetailScreenState();
}

class _PlayerDetailScreenState extends ConsumerState<PlayerDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this)..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  UserDatabase get _db => ref.read(userDatabaseProvider);

  Future<void> _rename(Player player) async {
    final name = await showTextInputDialog(context, title: context.l10n.rename, initial: player.name);
    if (name != null) await _db.updatePlayer(player.id, PlayersCompanion(name: Value(name)));
  }

  Future<void> _delete(Player player) async {
    if (!await confirmDelete(context, context.l10n.deletePlayerConfirm(player.name))) return;
    final files = await _db.deletePlayer(player.id);
    await ref.read(mediaStoreProvider).delete(files);
    if (mounted) context.pop();
  }

  Future<void> _changePhoto(Player player) async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.fromGallery),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.takePhoto),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          if (player.photoFile != null)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: Text(l10n.removePhoto),
              onTap: () => Navigator.pop(context, false),
            ),
        ]),
      ),
    );
    if (source == null) return;
    final store = ref.read(mediaStoreProvider);
    String? name;
    if (source is ImageSource) {
      final picked = await ImagePicker().pickImage(source: source, maxWidth: 1080, maxHeight: 1080, imageQuality: 85);
      if (picked == null) return;
      name = await store.import(picked.path, prefix: 'photo');
    }
    await _db.updatePlayer(player.id, PlayersCompanion(photoFile: Value(name)));
    await store.delete([player.photoFile]);
  }

  Future<void> _addImages(Player player) async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.fromGallery),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.takePhoto),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
        ]),
      ),
    );
    if (source == null) return;
    final picker = ImagePicker();
    final picked = source == ImageSource.gallery
        ? await picker.pickMultiImage(maxWidth: 1080, maxHeight: 1080, imageQuality: 85)
        : [?await picker.pickImage(source: source, maxWidth: 1080, maxHeight: 1080, imageQuality: 85)];
    if (picked.isEmpty || !mounted) return;
    final moments = await showMomentsPicker(context, title: l10n.imageMomentsTitle(picked.length));
    if (moments == null) return;
    final store = ref.read(mediaStoreProvider);
    for (final x in picked) {
      final name = await store.import(x.path, prefix: 'img');
      await _db.addPlayerMedia(PlayerMediaItemsCompanion.insert(
        playerId: player.id,
        kind: PlayerMediaKind.image,
        file: Value(name),
        moments: Value([for (final m in moments) m.name]),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final player = ref.watch(playerProvider(widget.playerId)).value;
    if (player == null) return Scaffold(appBar: AppBar());
    final counts = ref.watch(playerCountsProvider).value?[player.id] ?? (0, 0, 0);

    final fab = switch (_tabs.index) {
      0 => FloatingActionButton.extended(
          onPressed: () => showPlayerDeckEditor(context, playerId: player.id),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.newPlayerDeck),
        ),
      1 => FloatingActionButton.extended(
          onPressed: () => _addImages(player),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(l10n.addImages),
        ),
      _ => FloatingActionButton.extended(
          onPressed: () => showPhraseEditor(context, player: player),
          icon: const Icon(Icons.add_comment_outlined),
          label: Text(l10n.newPhrase),
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(player.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => v == 'rename' ? _rename(player) : _delete(player),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
              PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
            ],
          ),
        ],
      ),
      floatingActionButton: fab,
      body: Column(
        children: [
          _Header(player: player, onPhoto: () => _changePhoto(player)),
          TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: '${l10n.playerDecks} · ${counts.$1}'),
              Tab(text: '${l10n.playerImages} · ${counts.$2}'),
              Tab(text: '${l10n.playerPhrases} · ${counts.$3}'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _DecksTab(playerId: player.id),
                _ImagesTab(playerId: player.id),
                _PhrasesTab(player: player),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.player, required this.onPhoto});
  final Player player;
  final VoidCallback onPhoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final db = ref.read(userDatabaseProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: onPhoto,
            child: Stack(children: [
              PlayerAvatar.of(player, size: 76),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 2),
                  ),
                  child: const Icon(Icons.photo_camera_rounded, size: 14),
                ),
              ),
            ]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 32,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (var i = 0; i < kPlayerColors.length; i++)
                        GestureDetector(
                          onTap: () => db.updatePlayer(player.id, PlayersCompanion(colorIndex: Value(i))),
                          child: Container(
                            width: 26,
                            height: 26,
                            margin: const EdgeInsets.only(right: 8, top: 3),
                            decoration: BoxDecoration(
                              color: kPlayerColors[i],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: player.colorIndex % kPlayerColors.length == i ? scheme.onSurface : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () => showVoiceSheet(context, player),
                  icon: const Icon(Icons.record_voice_over_outlined, size: 18),
                  label: Text(l10n.playerVoice),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Mazzi

class _DecksTab extends ConsumerWidget {
  const _DecksTab({required this.playerId});
  final int playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final decks = ref.watch(playerDecksProvider(playerId)).value;
    if (decks == null) return const SizedBox.shrink();
    if (decks.isEmpty) return PlaceholderView(icon: Icons.style_outlined, message: l10n.playerDecksEmpty);
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 96),
      itemCount: decks.length,
      itemBuilder: (context, i) {
        final d = decks[i];
        return ListTile(
          leading: PlayerDeckArt.of(d, width: 72, height: 50),
          title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
            d.useCount == 0 ? l10n.deckNeverUsed : l10n.deckUsedTimes(d.useCount),
            style: TextStyle(color: muted, fontSize: 13),
          ),
          onTap: () => showPlayerDeckEditor(context, playerId: playerId, deck: d),
        );
      },
    );
  }
}

// ------------------------------------------------------------------ Immagini

class _ImagesTab extends ConsumerStatefulWidget {
  const _ImagesTab({required this.playerId});
  final int playerId;

  @override
  ConsumerState<_ImagesTab> createState() => _ImagesTabState();
}

class _ImagesTabState extends ConsumerState<_ImagesTab> {
  Moment? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = ref.watch(playerMediaProvider(widget.playerId)).value;
    if (media == null) return const SizedBox.shrink();
    final images = media.where((m) => m.kind == PlayerMediaKind.image).toList();
    if (images.isEmpty) return PlaceholderView(icon: Icons.photo_library_outlined, message: l10n.playerImagesEmpty);
    final shown = _filter == null ? images : images.where((m) => momentsOf(m.moments).contains(_filter)).toList();
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Column(
      children: [
        MomentFilterBar(
          items: [for (final m in images) momentsOf(m.moments)],
          selected: _filter,
          onSelected: (m) => setState(() => _filter = m),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 130,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemCount: shown.length,
            itemBuilder: (context, i) {
              final m = shown[i];
              final linked = media.where((p) => p.imageId == m.id).length;
              return GestureDetector(
                onTap: () => _showImage(m),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(fit: StackFit.expand, children: [
                    MediaImage(m.file, cacheWidth: (130 * dpr).round()),
                    Positioned(
                      left: 4,
                      right: 4,
                      bottom: 4,
                      child: Row(children: [
                        for (final moment in momentsOf(m.moments).take(4))
                          Container(
                            margin: const EdgeInsets.only(right: 3),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                            child: Icon(moment.icon, size: 12, color: Colors.white),
                          ),
                        const Spacer(),
                        if (linked > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.chat_bubble_rounded, size: 10, color: Colors.white),
                              const SizedBox(width: 2),
                              Text('$linked', style: const TextStyle(color: Colors.white, fontSize: 11)),
                            ]),
                          ),
                      ]),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showImage(PlayerMedia image) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _ImageSheet(playerId: widget.playerId, imageId: image.id),
      );
}

class _ImageSheet extends ConsumerWidget {
  const _ImageSheet({required this.playerId, required this.imageId});
  final int playerId;
  final int imageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final media = ref.watch(playerMediaProvider(playerId)).value ?? const <PlayerMedia>[];
    final image = media.where((m) => m.id == imageId).firstOrNull;
    if (image == null) return const SizedBox(height: 120);
    final linked = media.where((m) => m.imageId == imageId).length;
    final db = ref.read(userDatabaseProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.42),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: MediaImage(image.file, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.moments, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          MomentSelector(
            selected: momentsOf(image.moments),
            onChanged: (s) => db.updatePlayerMedia(
              image.id,
              PlayerMediaItemsCompanion(moments: Value([for (final m in s) m.name])),
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.linkedPhrases(linked), style: TextStyle(color: muted, fontSize: 13)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l10n.delete),
            onPressed: () async {
              if (!await confirmDelete(context, l10n.deleteImageConfirm)) return;
              final file = await db.deletePlayerMedia(image.id);
              await ref.read(mediaStoreProvider).delete([file]);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Frasi

class _PhrasesTab extends ConsumerStatefulWidget {
  const _PhrasesTab({required this.player});
  final Player player;

  @override
  ConsumerState<_PhrasesTab> createState() => _PhrasesTabState();
}

class _PhrasesTabState extends ConsumerState<_PhrasesTab> {
  Moment? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final media = ref.watch(playerMediaProvider(widget.player.id)).value;
    if (media == null) return const SizedBox.shrink();
    final phrases = media.where((m) => m.kind == PlayerMediaKind.phrase).toList();
    if (phrases.isEmpty) return PlaceholderView(icon: Icons.chat_bubble_outline_rounded, message: l10n.playerPhrasesEmpty);
    final shown = _filter == null ? phrases : phrases.where((m) => momentsOf(m.moments).contains(_filter)).toList();
    final images = {for (final m in media.where((m) => m.kind == PlayerMediaKind.image)) m.id: m};
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Column(
      children: [
        MomentFilterBar(
          items: [for (final m in phrases) momentsOf(m.moments)],
          selected: _filter,
          onSelected: (m) => setState(() => _filter = m),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: shown.length,
            itemBuilder: (context, i) {
              final m = shown[i];
              final image = images[m.imageId];
              final text = m.body?.trim() ?? '';
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: image != null
                        ? MediaImage(image.file, cacheWidth: (46 * dpr).round())
                        : ColoredBox(
                            color: scheme.surfaceContainerHigh,
                            child: Icon(
                              m.file != null ? Icons.mic_rounded : Icons.record_voice_over_outlined,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                  ),
                ),
                title: Text(
                  text.isEmpty ? l10n.audioPhrase : '“$text”',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    if (m.file != null) l10n.audioPhrase,
                    for (final moment in momentsOf(m.moments)) moment.label(l10n),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
                ),
                trailing: IconButton(
                  tooltip: l10n.listen,
                  icon: const Icon(Icons.play_arrow_rounded),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    playPhrase(ref, widget.player, text: m.body, audioFile: m.file);
                  },
                ),
                onTap: () => showPhraseEditor(context, player: widget.player, phrase: m),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Voce

Future<void> showVoiceSheet(BuildContext context, Player player) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _VoiceSheet(player: player),
    );

class _VoiceSheet extends ConsumerStatefulWidget {
  const _VoiceSheet({required this.player});
  final Player player;

  @override
  ConsumerState<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends ConsumerState<_VoiceSheet> {
  late double _pitch = widget.player.ttsPitch;
  late double _rate = widget.player.ttsRate;
  late String? _voice = widget.player.ttsVoice;
  late final _text = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_text.text.isEmpty) _text.text = context.l10n.voiceSample;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() => ref
      .read(userDatabaseProvider)
      .updatePlayer(widget.player.id, PlayersCompanion(ttsPitch: Value(_pitch), ttsRate: Value(_rate), ttsVoice: Value(_voice)));

  Future<void> _preview([String? text]) => playPhrase(
        ref,
        widget.player.copyWith(ttsPitch: _pitch, ttsRate: _rate, ttsVoice: Value(_voice)),
        text: text ?? _text.text,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.playerVoice, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(l10n.playerVoiceHint, style: TextStyle(color: muted, fontSize: 13)),
          const SizedBox(height: 16),
          TextField(controller: _text, decoration: InputDecoration(labelText: l10n.voiceTestText)),
          const SizedBox(height: 12),
          VoicePickerList(
            selected: _voice,
            noneLabel: l10n.voiceUseDefault,
            onSelected: (v) {
              setState(() => _voice = v);
              _save();
            },
            onPreview: (v) {
              final previous = _voice;
              _voice = v;
              _preview();
              _voice = previous;
            },
          ),
          const SizedBox(height: 12),
          Text('${l10n.voicePitch} · ${_pitch.toStringAsFixed(1)}'),
          Slider(
            value: _pitch,
            min: 0.5,
            max: 2.0,
            divisions: 15,
            onChanged: (v) => setState(() => _pitch = v),
            onChangeEnd: (_) => _save(),
          ),
          Text('${l10n.voiceRate} · ${_rate.toStringAsFixed(2)}'),
          Slider(
            value: _rate,
            min: 0.1,
            max: 1.0,
            divisions: 18,
            onChanged: (v) => setState(() => _rate = v),
            onChangeEnd: (_) => _save(),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.listen),
            onPressed: _preview,
          ),
        ],
      ),
    );
  }
}

/// Scelta dei momenti (es. per le immagini appena aggiunte). Null se annullato.
Future<Set<Moment>?> showMomentsPicker(BuildContext context, {required String title}) =>
    showModalBottomSheet<Set<Moment>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        var selected = <Moment>{Moment.any};
        return StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                MomentSelector(selected: selected, onChanged: (s) => setState(() => selected = s)),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(context, selected.isEmpty ? {Moment.any} : selected),
                  child: Text(context.l10n.save),
                ),
              ],
            ),
          ),
        );
      },
    );
