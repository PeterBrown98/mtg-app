import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog_sync/catalog_providers.dart';
import '../../core/catalog_sync/catalog_sync_controller.dart';
import '../../core/l10n/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/services/backup_archive.dart';
import '../../core/services/file_transfer.dart';
import '../../shared/widgets/user_dialogs.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../lifetap/reactions/reaction_engine.dart';
import '../players/player_providers.dart';
import '../players/widgets/voice_picker.dart';
import '../lifetap/reactions/reaction_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreSettings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _SectionHeader(l10n.settingsAppearance),
          _LabeledControl(
            label: l10n.settingsTheme,
            child: _PalettePicker(selected: settings.palette, onSelected: notifier.setPalette),
          ),
          _SectionHeader(l10n.settingsLanguage),
          _LabeledControl(
            label: l10n.settingsUiLanguage,
            child: _LanguagePicker(value: settings.uiLanguage, onChanged: notifier.setUiLanguage),
          ),
          _LabeledControl(
            label: l10n.settingsCardLanguage,
            child: _LanguagePicker(value: settings.cardLanguage, onChanged: notifier.setCardLanguage),
          ),
          _SectionHeader(l10n.settingsDecks),
          ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: Text(l10n.deckTags),
            subtitle: Text(l10n.deckTagsHint),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.deckTags),
          ),
          _SectionHeader(l10n.settingsGame),
          const _ReactionsSection(),
          _SectionHeader(l10n.settingsCatalog),
          const _CatalogSection(),
          _SectionHeader(l10n.settingsData),
          ListTile(
            leading: const Icon(Icons.upload_file_rounded),
            title: Text(l10n.backupExport),
            subtitle: Text(l10n.backupExportHint),
            onTap: () async {
              final bytes = await buildBackupArchive(
                ref.read(userDatabaseProvider),
                ref.read(appPathsProvider).mediaDir,
              );
              await shareBytesFile(
                fileName: datedFileName('mtg-companion-backup', 'zip'),
                bytes: bytes,
                mimeType: 'application/zip',
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore_rounded),
            title: Text(l10n.backupRestore),
            subtitle: Text(l10n.backupRestoreHint),
            onTap: () => _restoreBackup(context, ref),
          ),
          _SectionHeader(l10n.settingsAbout),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              l10n.aboutDisclaimer,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13, height: 1.45),
            ),
          ),
          ListTile(
            title: Text(l10n.aboutLicenses),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showLicensePage(context: context, applicationName: l10n.appTitle),
          ),
        ],
      ),
    );
  }
}

Future<void> _restoreBackup(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final bytes = await pickBytesFile(extensions: const ['zip', 'json']);
  if (bytes == null || !context.mounted) return;
  if (!await confirmDelete(context, l10n.backupRestoreConfirm, confirmLabel: l10n.backupRestoreAction)) return;
  String message;
  try {
    final result = await restoreBackupBytes(
      ref.read(userDatabaseProvider),
      ref.read(appPathsProvider).mediaDir,
      bytes,
    );
    message = l10n.backupRestored(result.lists, result.decks);
  } catch (e) {
    message = l10n.catalogError('$e');
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _CatalogSection extends ConsumerWidget {
  const _CatalogSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final info = ref.watch(catalogProvider).value?.info;
    final sync = ref.watch(catalogSyncProvider);
    final dateFormat = DateFormat.yMMMd(locale).add_Hm();
    final numberFormat = NumberFormat.decimalPattern(locale);

    final status = switch (sync.phase) {
      SyncPhase.checking => l10n.catalogChecking,
      SyncPhase.downloading => l10n.catalogDownloading(((sync.progress ?? 0) * 100).round()),
      SyncPhase.installing => l10n.catalogInstalling,
      SyncPhase.upToDate => l10n.catalogUpToDate,
      SyncPhase.updated => l10n.catalogUpdated,
      SyncPhase.failed => l10n.catalogError('${sync.error}'),
      SyncPhase.appUpdateRequired => l10n.appUpdateRequired,
      SyncPhase.idle => null,
    };

    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Expanded(child: Text(label, style: TextStyle(color: muted))),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500).tabular),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (info != null) ...[
          row(l10n.catalogVersion, info.catalogVersion),
          if (info.scryfallUpdatedAt != null)
            row(l10n.catalogDataDate, dateFormat.format(info.scryfallUpdatedAt!.toLocal())),
          row(l10n.catalogContents,
              '${numberFormat.format(info.oracleCards)} / ${numberFormat.format(info.printings)}'),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: OutlinedButton.icon(
            onPressed: sync.isBusy ? null : () => ref.read(catalogSyncProvider.notifier).sync(),
            icon: const Icon(Icons.sync_rounded, size: 18),
            label: Text(l10n.catalogCheckUpdates),
          ),
        ),
        if (sync.phase == SyncPhase.downloading)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: LinearProgressIndicator(value: sync.progress),
          ),
        if (status != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              status,
              style: TextStyle(
                color: sync.phase == SyncPhase.failed ? Theme.of(context).colorScheme.error : muted,
                fontSize: 13,
              ).tabular,
            ),
          ),
      ],
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({required this.value, required this.onChanged});

  final AppLanguage value;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<AppLanguage>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: AppLanguage.it, label: Text(l10n.languageItalian)),
        ButtonSegment(value: AppLanguage.en, label: Text(l10n.languageEnglish)),
      ],
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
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

class _LabeledControl extends StatelessWidget {
  const _LabeledControl({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: child),
        ],
      ),
    );
  }
}

/// Reazioni in partita: frequenza, momenti speciali, pausa minima, soglia "vicino alla morte".
class _ReactionsSection extends ConsumerWidget {
  const _ReactionsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final settings = ref.watch(reactionSettingsProvider);
    final notifier = ref.read(reactionSettingsProvider.notifier);

    Widget chips<T>(List<(T, String)> options, T value, ValueChanged<T> onSelected) => Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (v, label) in options)
              ChoiceChip(label: Text(label), selected: v == value, onSelected: (_) => onSelected(v)),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(l10n.reactionsHint, style: TextStyle(color: muted, fontSize: 13)),
        ),
        ListTile(
          leading: const Icon(Icons.record_voice_over_outlined),
          title: Text(l10n.defaultVoice),
          subtitle: Text(l10n.defaultVoiceHint),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            showDragHandle: true,
            builder: (_) => const _DefaultVoiceSheet(),
          ),
        ),
        _LabeledControl(
          label: l10n.reactionFrequency,
          child: chips(
            [
              (ReactionFrequency.off, l10n.frequencyOff),
              (ReactionFrequency.rare, l10n.frequencyRare),
              (ReactionFrequency.normal, l10n.frequencyNormal),
              (ReactionFrequency.often, l10n.frequencyOften),
              (ReactionFrequency.always, l10n.frequencyAlways),
            ],
            settings.frequency,
            notifier.setFrequency,
          ),
        ),
        SwitchListTile(
          title: Text(l10n.reactionSpecialAlways),
          subtitle: Text(l10n.reactionSpecialAlwaysHint),
          value: settings.specialAlways,
          onChanged: settings.frequency == ReactionFrequency.off ? null : notifier.setSpecialAlways,
        ),
        _LabeledControl(
          label: l10n.reactionCooldown,
          child: chips([for (final s in const [10, 20, 30, 60]) (s, l10n.secondsShort(s))], settings.cooldownSeconds,
              notifier.setCooldown),
        ),
        _LabeledControl(
          label: l10n.nearDeathThreshold,
          child: chips(
            [(0, l10n.thresholdAuto), for (final v in const [5, 10, 15]) (v, '≤ $v')],
            settings.nearDeathThreshold,
            notifier.setNearDeathThreshold,
          ),
        ),
      ],
    );
  }
}

class _DefaultVoiceSheet extends ConsumerWidget {
  const _DefaultVoiceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.defaultVoice, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(l10n.defaultVoiceHint, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
          const SizedBox(height: 8),
          VoicePickerList(
            selected: ref.watch(defaultVoiceProvider),
            noneLabel: l10n.voicePhoneDefault,
            onSelected: (v) => ref.read(defaultVoiceProvider.notifier).set(v),
            onPreview: (v) => ref.read(voiceProvider).speak(
                  l10n.voiceSample,
                  language: ttsLanguage(ref.read(settingsProvider)),
                  voice: v,
                ),
          ),
        ],
      ),
    );
  }
}


String paletteName(AppLocalizations l10n, AppPalette p) => switch (p) {
      AppPalette.notte => l10n.paletteNotte,
      AppPalette.isola => l10n.paletteIsola,
      AppPalette.palude => l10n.palettePalude,
      AppPalette.montagna => l10n.paletteMontagna,
      AppPalette.foresta => l10n.paletteForesta,
      AppPalette.pianura => l10n.palettePianura,
    };

/// Scelta del tema: una miniatura per palette (sfondo, scheda, pulsante e colore secondario).
class _PalettePicker extends StatelessWidget {
  const _PalettePicker({required this.selected, required this.onSelected});
  final AppPalette selected;
  final ValueChanged<AppPalette> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: AppPalette.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final p = AppPalette.values[i];
          final isSelected = p == selected;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onSelected(p);
            },
            child: Column(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 72,
                height: 88,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isSelected ? scheme.primary : p.border, width: isSelected ? 3 : 1),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    height: 30,
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.border),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(height: 5, width: 36, color: p.text.withValues(alpha: 0.85)),
                  const SizedBox(height: 4),
                  Container(height: 4, width: 26, color: p.textMuted),
                  const Spacer(),
                  Row(children: [
                    Container(
                      height: 12,
                      width: 28,
                      decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(6)),
                    ),
                    const SizedBox(width: 4),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: p.secondary, shape: BoxShape.circle)),
                  ]),
                ]),
              ),
              const SizedBox(height: 6),
              Text(
                paletteName(l10n, p),
                style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500),
              ),
            ]),
          );
        },
      ),
    );
  }
}
