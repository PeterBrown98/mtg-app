import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';

import '../../../core/database/user/user_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../shared/widgets/user_dialogs.dart';
import '../data/media_store.dart';
import '../data/moments.dart';
import '../player_providers.dart';
import 'player_visuals.dart';

/// Editor di una frase: testo letto dalla voce del giocatore oppure audio (registrato
/// o caricato), momenti e immagine abbinata. Pulsante "Ascolta" per provarla subito.
Future<void> showPhraseEditor(BuildContext context, {required Player player, PlayerMedia? phrase}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _PhraseEditor(player: player, phrase: phrase),
    );

class _PhraseEditor extends ConsumerStatefulWidget {
  const _PhraseEditor({required this.player, this.phrase});
  final Player player;
  final PlayerMedia? phrase;

  @override
  ConsumerState<_PhraseEditor> createState() => _PhraseEditorState();
}

class _PhraseEditorState extends ConsumerState<_PhraseEditor> {
  late final _text = TextEditingController(text: widget.phrase?.body ?? '');
  late bool _audioMode = widget.phrase?.file != null;
  late String? _audioFile = widget.phrase?.file;
  late Set<Moment> _moments = widget.phrase == null ? {Moment.any} : momentsOf(widget.phrase!.moments);
  late int? _imageId = widget.phrase?.imageId;

  /// File audio creati in questa sessione: quelli non salvati vengono eliminati alla chiusura.
  final _created = <String>{};
  bool _saved = false;

  final _recorder = AudioRecorder();
  bool _recording = false;
  final _elapsed = Stopwatch();
  Timer? _ticker;

  late final MediaStore _store;

  @override
  void initState() {
    super.initState();
    _store = ref.read(mediaStoreProvider);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.dispose();
    _text.dispose();
    final keep = _saved ? _audioFile : widget.phrase?.file;
    _store.delete(_created.where((f) => f != keep));
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    final store = _store;
    if (_recording) {
      final path = await _recorder.stop();
      _ticker?.cancel();
      _elapsed.stop();
      setState(() {
        _recording = false;
        if (path != null) _audioFile = p.basename(path);
      });
      return;
    }
    if (!await _recorder.hasPermission()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.micPermissionDenied)));
      }
      return;
    }
    final name = store.newName('rec', 'm4a');
    _created.add(name);
    await store.dir.create(recursive: true);
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: store.file(name).path);
    _elapsed
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) => setState(() {}));
    setState(() => _recording = true);
  }

  Future<void> _importAudio() async {
    final file = await FilePicker.pickFile(type: FileType.audio);
    if (file == null) return;
    final name = await ref
        .read(mediaStoreProvider)
        .writeBytes(await file.readAsBytes(), prefix: 'aud', extension: file.extension ?? 'm4a');
    _created.add(name);
    setState(() => _audioFile = name);
  }

  bool get _canSave =>
      !_recording && (_audioMode ? _audioFile != null : _text.text.trim().isNotEmpty) && _moments.isNotEmpty;

  Future<void> _listen() => playPhrase(
        ref,
        widget.player,
        text: _text.text,
        audioFile: _audioMode ? _audioFile : null,
      );

  Future<void> _save() async {
    final db = ref.read(userDatabaseProvider);
    final text = _text.text.trim();
    final file = _audioMode ? _audioFile : null;
    final moments = Value([for (final m in _moments) m.name]);
    if (widget.phrase == null) {
      await db.addPlayerMedia(PlayerMediaItemsCompanion.insert(
        playerId: widget.player.id,
        kind: PlayerMediaKind.phrase,
        body: Value(text.isEmpty ? null : text),
        file: Value(file),
        imageId: Value(_imageId),
        moments: moments,
      ));
    } else {
      await db.updatePlayerMedia(
        widget.phrase!.id,
        PlayerMediaItemsCompanion(
          body: Value(text.isEmpty ? null : text),
          file: Value(file),
          imageId: Value(_imageId),
          moments: moments,
        ),
      );
      // Il vecchio audio sostituito o tolto non serve più.
      final old = widget.phrase!.file;
      if (old != null && old != file) await ref.read(mediaStoreProvider).delete([old]);
    }
    _audioFile = file;
    _saved = true;
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, context.l10n.deletePhraseConfirm)) return;
    final file = await ref.read(userDatabaseProvider).deletePlayerMedia(widget.phrase!.id);
    await ref.read(mediaStoreProvider).delete([file]);
    if (mounted) Navigator.pop(context);
  }

  String _duration(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final images = (ref.watch(playerMediaProvider(widget.player.id)).value ?? const <PlayerMedia>[])
        .where((m) => m.kind == PlayerMediaKind.image)
        .toList();
    final dpr = MediaQuery.devicePixelRatioOf(context);

    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.phrase == null ? l10n.newPhrase : l10n.editPhrase,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, icon: const Icon(Icons.record_voice_over_outlined), label: Text(l10n.phraseVoice)),
              ButtonSegment(value: true, icon: const Icon(Icons.mic_none_rounded), label: Text(l10n.audioPhrase)),
            ],
            selected: {_audioMode},
            onSelectionChanged: _recording ? null : (s) => setState(() => _audioMode = s.first),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _text,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: _audioMode ? l10n.phraseCaption : l10n.phraseText),
            onChanged: (_) => setState(() {}),
          ),
          if (_audioMode) ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  style: _recording ? FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError) : null,
                  onPressed: _toggleRecording,
                  icon: Icon(_recording ? Icons.stop_rounded : Icons.mic_rounded),
                  label: Text(_recording ? '${l10n.stopRecording} · ${_duration(_elapsed.elapsed)}' : l10n.record),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _recording ? null : _importAudio,
                  icon: const Icon(Icons.audio_file_outlined),
                  label: Text(l10n.importAudio),
                ),
              ),
            ]),
            if (_audioFile != null && !_recording)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(children: [
                  Icon(Icons.check_circle_rounded, size: 18, color: scheme.primary),
                  const SizedBox(width: 6),
                  Expanded(child: Text(l10n.audioReady, style: TextStyle(color: scheme.onSurfaceVariant))),
                ]),
              ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _recording || (_audioMode ? _audioFile == null : _text.text.trim().isEmpty) ? null : _listen,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.listen),
          ),
          label(l10n.moments),
          MomentSelector(selected: _moments, onChanged: (s) => setState(() => _moments = s)),
          label(l10n.linkedImage),
          SizedBox(
            height: 72,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _ImageChoice(
                  selected: _imageId == null,
                  onTap: () => setState(() => _imageId = null),
                  child: ColoredBox(
                    color: scheme.surfaceContainerHigh,
                    child: Center(child: Text(l10n.none, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12))),
                  ),
                ),
                for (final img in images)
                  _ImageChoice(
                    selected: _imageId == img.id,
                    onTap: () => setState(() => _imageId = img.id),
                    child: MediaImage(img.file, cacheWidth: (72 * dpr).round()),
                  ),
              ],
            ),
          ),
          if (images.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l10n.linkedImageHint, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
            ),
          const SizedBox(height: 20),
          Row(children: [
            if (widget.phrase != null)
              IconButton(
                tooltip: l10n.delete,
                color: scheme.error,
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            const Spacer(),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            const SizedBox(width: 8),
            FilledButton(onPressed: _canSave ? _save : null, child: Text(l10n.save)),
          ]),
        ],
      ),
    );
  }
}

class _ImageChoice extends StatelessWidget {
  const _ImageChoice({required this.selected, required this.onTap, required this.child});
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 72,
          height: 72,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent,
              width: 3,
            ),
          ),
          child: ClipRRect(borderRadius: BorderRadius.circular(7), child: child),
        ),
      );
}
