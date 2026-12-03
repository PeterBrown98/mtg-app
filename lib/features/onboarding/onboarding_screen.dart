import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog_sync/catalog_sync_controller.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';

/// Primo avvio: scarica il catalogo con barra di avanzamento.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  @override
  void initState() {
    super.initState();
    // Parte subito: senza catalogo l'app non è utilizzabile.
    Future.microtask(() => ref.read(catalogSyncProvider.notifier).sync(force: true));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sync = ref.watch(catalogSyncProvider);
    final locale = Localizations.localeOf(context);

    final (String status, bool showProgress, bool canRetry) = switch (sync.phase) {
      SyncPhase.idle || SyncPhase.checking => (l10n.onboardingChecking, true, false),
      SyncPhase.downloading => (
          l10n.onboardingDownloading(formatBytes(sync.received, locale), formatBytes(sync.total, locale)),
          true,
          false,
        ),
      SyncPhase.installing ||
      SyncPhase.updated ||
      SyncPhase.upToDate =>
        (l10n.onboardingInstalling, true, false),
      SyncPhase.failed => (l10n.onboardingFailed, false, true),
      SyncPhase.appUpdateRequired => (l10n.appUpdateRequired, false, false),
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(flex: 2),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.auto_awesome_rounded, color: scheme.primary, size: 28),
              ),
              const SizedBox(height: 28),
              Text(
                l10n.onboardingTitle,
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.onboardingSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
              ),
              const Spacer(flex: 3),
              if (showProgress) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: sync.phase == SyncPhase.downloading ? sync.progress : null,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Text(
                status,
                style: theme.textTheme.bodyMedium?.tabular.copyWith(
                  color: sync.phase == SyncPhase.failed ? scheme.error : scheme.onSurfaceVariant,
                ),
              ),
              if (sync.phase == SyncPhase.failed && sync.error != null) ...[
                const SizedBox(height: 6),
                Text(
                  '${sync.error}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 24),
              if (canRetry)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => ref.read(catalogSyncProvider.notifier).sync(force: true),
                    child: Text(l10n.onboardingRetry),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
