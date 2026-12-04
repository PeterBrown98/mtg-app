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
    final mood = await showMoodPicker(context, title: l10n.imageMoodTitle(picked.length));
    if (mood == null) return;
    final store = ref.read(mediaStoreProvider);
    for (final x in picked) {
      final name = await store.import(x.path, prefix: 'img');
      await _db.addPlayerMedia(PlayerMediaItemsCompanion.insert(
        playerId: player.id,
        kind: PlayerMediaKind.image,
        file: Value(name),
        mood: Value(mood),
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
          IconButton(
            tooltip: l10n.reactionsInfo,
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => showReactionsInfo(context),
          ),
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

/// Intestazione di una sezione (categoria o momento) con conteggio.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count, this.leading, this.color, this.onTap, this.collapsed});
  final String title;
  final int count;
  final Widget? leading;
  final Color? color;
  final VoidCallback? onTap;
  final bool? collapsed;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 6),
        child: Row(children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(child: Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: color))),
          Text('$count', style: TextStyle(color: muted, fontWeight: FontWeight.w600)),
          if (collapsed != null)
            Icon(collapsed! ? Icons.expand_more_rounded : Icons.expand_less_rounded, color: muted, size: 20),
        ]),
      ),
    );
  }
}

/// Immagini divise in tre sezioni: positive, negative, neutre.
class _ImagesTab extends ConsumerWidget {
  const _ImagesTab({required this.playerId});
  final int playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final media = ref.watch(playerMediaProvider(playerId)).value;
    if (media == null) return const SizedBox.shrink();
    final images = media.where((m) => m.kind == PlayerMediaKind.image).toList();
    if (images.isEmpty) return PlaceholderView(icon: Icons.photo_library_outlined, message: l10n.playerImagesEmpty);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return CustomScrollView(
      slivers: [
        for (final mood in Mood.values) ...[
          SliverToBoxAdapter(
            child: _SectionHeader(
              title: mood.label(l10n),
              count: images.where((i) => (i.mood ?? Mood.neutral) == mood).length,
              leading: Text(mood.emoji(), style: const TextStyle(fontSize: 18)),
              color: mood.color,
            ),
          ),
          if (!images.any((i) => (i.mood ?? Mood.neutral) == mood))
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text(
                  Moment.ofMood(mood).map((m) => m.label(l10n)).join(' · '),
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: Builder(builder: (context) {
              final list = images.where((i) => (i.mood ?? Mood.neutral) == mood).toList();
              return SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 110,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: list.length,
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    showDragHandle: true,
                    builder: (_) => _ImageSheet(playerId: playerId, imageId: list[i].id),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: MediaImage(list[i].file, cacheWidth: (110 * dpr).round()),
                  ),
                ),
              );
            }),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

class _ImageSheet extends ConsumerWidget {
  const _ImageSheet({required this.playerId, required this.imageId});
  final int playerId;
  final int imageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final media = ref.watch(playerMediaProvider(playerId)).value ?? const <PlayerMedia>[];
    final image = media.where((m) => m.id == imageId).firstOrNull;
    if (image == null) return const SizedBox(height: 120);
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
          Text(l10n.moodCategory, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          MoodSelector(
            selected: image.mood ?? Mood.neutral,
            onChanged: (mood) => db.updatePlayerMedia(image.id, PlayerMediaItemsCompanion(mood: Value(mood))),
          ),
          const SizedBox(height: 20),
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

/// Frasi raggruppate per momento (una frase con più momenti compare in ognuno), con i
/// momenti divisi per categoria. Le sezioni si chiudono con un tocco.
class _PhrasesTab extends ConsumerStatefulWidget {
  const _PhrasesTab({required this.player});
  final Player player;

  @override
  ConsumerState<_PhrasesTab> createState() => _PhrasesTabState();
}

class _PhrasesTabState extends ConsumerState<_PhrasesTab> {
  final _collapsed = <Moment>{};

  void _toggle(Moment m) => setState(() => _collapsed.contains(m) ? _collapsed.remove(m) : _collapsed.add(m));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final media = ref.watch(playerMediaProvider(widget.player.id)).value;
    if (media == null) return const SizedBox.shrink();
    final phrases = media.where((m) => m.kind == PlayerMediaKind.phrase).toList();
    if (phrases.isEmpty) return PlaceholderView(icon: Icons.chat_bubble_outline_rounded, message: l10n.playerPhrasesEmpty);
    final names = {for (final p in ref.watch(playersProvider).value ?? const <Player>[]) p.id: p.name};

    final byMoment = <Moment, List<PlayerMedia>>{};
    for (final p in phrases) {
      final moments = momentsOf(p.moments);
      for (final m in moments.isEmpty ? {Moment.any} : moments) {
        (byMoment[m] ??= []).add(p);
      }
    }

    Widget tile(PlayerMedia m) {
      final text = m.body?.trim() ?? '';
      final target = names[m.targetPlayerId];
      return ListTile(
        contentPadding: const EdgeInsets.only(left: 28, right: 8),
        leading: Icon(m.file != null ? Icons.mic_rounded : Icons.record_voice_over_outlined, color: scheme.onSurfaceVariant),
        title: Text(text.isEmpty ? l10n.audioPhrase : '“$text”', maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: target == null
            ? null
            : Text('→ $target', style: TextStyle(color: scheme.primary, fontSize: 12, fontWeight: FontWeight.w600)),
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
    }

    List<Moment> momentsIn(Mood mood) => [...Moment.ofMood(mood), if (mood == Mood.neutral) Moment.any];

    return CustomScrollView(
      slivers: [
        for (final mood in Mood.values)
          if (momentsIn(mood).any(byMoment.containsKey)) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  '${mood.emoji()}  ${mood.label(l10n).toUpperCase()}',
                  style: TextStyle(color: mood.color, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1),
                ),
              ),
            ),
            for (final moment in momentsIn(mood))
              if (byMoment[moment] case final list?) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    title: moment.label(l10n),
                    count: list.length,
                    leading: Icon(moment.icon, size: 20, color: mood.color),
                    collapsed: _collapsed.contains(moment),
                    onTap: () => _toggle(moment),
                  ),
                ),
                if (!_collapsed.contains(moment))
                  SliverList.builder(itemCount: list.length, itemBuilder: (_, i) => tile(list[i])),
              ],
          ],
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

// ------------------------------------------------------------------ Come funziona

/// Legenda della struttura: categorie delle immagini, momenti, bersaglio, partita.
Future<void> showReactionsInfo(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        final l10n = context.l10n;
        final muted = Theme.of(context).colorScheme.onSurfaceVariant;
        Widget section(String title, String body, [Widget? extra]) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(body, style: TextStyle(color: muted, height: 1.35)),
                ?extra,
              ]),
            );
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.reactionsInfo, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              section(
                l10n.infoImagesTitle,
                l10n.infoImagesBody,
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final mood in Mood.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text.rich(TextSpan(children: [
                          TextSpan(
                            text: '${mood.emoji()} ${mood.label(l10n)}: ',
                            style: TextStyle(color: mood.color, fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: Moment.ofMood(mood).map((m) => m.label(l10n)).join(' · ')),
                        ])),
                      ),
                  ]),
                ),
              ),
              section(l10n.infoPhrasesTitle, l10n.infoPhrasesBody),
              section(l10n.infoTargetTitle, l10n.infoTargetBody),
              section(l10n.infoGameTitle, l10n.infoGameBody),
            ],
          ),
        );
      },
    );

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

/// Scelta della categoria delle immagini appena aggiunte. Null se annullato.
Future<Mood?> showMoodPicker(BuildContext context, {required String title}) => showModalBottomSheet<Mood>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final l10n = context.l10n;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              for (final mood in Mood.values)
                ListTile(
                  leading: Text(mood.emoji(), style: const TextStyle(fontSize: 24)),
                  title: Text(mood.label(l10n), style: TextStyle(color: mood.color, fontWeight: FontWeight.w700)),
                  subtitle: Text(Moment.ofMood(mood).map((m) => m.label(l10n)).join(' · ')),
                  onTap: () => Navigator.pop(context, mood),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
