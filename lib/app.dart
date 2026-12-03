import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/catalog_sync/catalog_providers.dart';
import 'core/catalog_sync/catalog_sync_controller.dart';
import 'core/l10n/l10n.dart';
import 'core/router/app_router.dart';
import 'core/settings/settings.dart';
import 'core/theme/app_theme.dart';

class MtgApp extends ConsumerStatefulWidget {
  const MtgApp({super.key});

  @override
  ConsumerState<MtgApp> createState() => _MtgAppState();
}

class _MtgAppState extends ConsumerState<MtgApp> {
  @override
  void initState() {
    super.initState();
    _checkCatalogUpdateOnStart();
  }

  /// All'avvio, se il catalogo è già installato, controlla in silenzio se c'è una
  /// versione più recente (il primo download lo gestisce l'onboarding).
  Future<void> _checkCatalogUpdateOnStart() async {
    try {
      final handle = await ref.read(catalogProvider.future);
      if (handle != null && mounted) {
        await ref.read(catalogSyncProvider.notifier).sync();
      }
    } catch (_) {
      // Catalogo illeggibile: se ne occupa l'onboarding.
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.uiLanguage.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
