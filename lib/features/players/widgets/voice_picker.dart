import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../data/voice.dart';
import '../player_providers.dart';

/// Etichetta di una voce, es. "Voce ITC · maschile · offline".
String voiceLabel(AppLocalizations l10n, TtsVoice v) => [
      l10n.voiceNamed(v.code),
      if (v.isMale == true) l10n.voiceMale,
      if (v.isMale == false) l10n.voiceFemale,
      v.network ? l10n.voiceOnline : l10n.voiceOffline,
    ].join(' · ');

/// Elenco delle voci installate: la prima opzione (null) è [noneLabel].
/// Ogni voce ha il suo pulsante ▶ per sentirla subito.
class VoicePickerList extends ConsumerWidget {
  const VoicePickerList({
    super.key,
    required this.selected,
    required this.noneLabel,
    required this.onSelected,
    required this.onPreview,
  });

  final String? selected;
  final String noneLabel;
  final ValueChanged<String?> onSelected;
  final ValueChanged<String?> onPreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final voices = ref.watch(ttsVoicesProvider);

    Widget row(String? name, String title, {String? subtitle}) => ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading: Icon(
            selected == name ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
            color: selected == name ? Theme.of(context).colorScheme.primary : muted,
          ),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle, style: TextStyle(color: muted, fontSize: 12)),
          trailing: IconButton(
            tooltip: l10n.listen,
            icon: const Icon(Icons.play_arrow_rounded),
            onPressed: () => onPreview(name),
          ),
          onTap: () {
            onSelected(name);
            onPreview(name);
          },
        );

    return voices.when(
      loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
      error: (_, _) => Text(l10n.voicesUnavailable, style: TextStyle(color: muted)),
      data: (list) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(null, noneLabel),
          for (final v in list) row(v.name, voiceLabel(l10n, v), subtitle: v.name),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.voicesUnavailable, style: TextStyle(color: muted, fontSize: 12)),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l10n.voicesInstallHint, style: TextStyle(color: muted, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
