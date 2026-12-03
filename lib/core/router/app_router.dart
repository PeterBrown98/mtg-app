import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/cards_search/card_detail_screen.dart';
import '../../features/cards_search/search_screen.dart';
import '../../features/collection/collection_screen.dart';
import '../../features/deckbuilder/decks_screen.dart';
import '../../features/lifetap/lifetap_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../shared/widgets/app_shell.dart';
import '../catalog_sync/catalog_providers.dart';

part 'app_router.g.dart';

abstract final class Routes {
  static const loading = '/loading';
  static const onboarding = '/onboarding';
  static const search = '/search';
  static const collection = '/collection';
  static const decks = '/decks';
  static const lifetap = '/lifetap';
  static const more = '/more';
  static const settings = '/more/settings';

  /// Scheda carta (dentro la tab Cerca); [printingId] seleziona la stampa iniziale.
  static String card(int oracleId, {int? printingId}) =>
      '/search/card/$oracleId${printingId != null ? '?p=$printingId' : ''}';
}

/// Stato del catalogo per il redirect: null = in caricamento.
enum _CatalogGate { loading, missing, ready }

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final gate = ValueNotifier(_CatalogGate.loading);
  ref.onDispose(gate.dispose);
  ref.listen(catalogProvider, (_, next) {
    gate.value = switch (next) {
      AsyncData(value: != null) => _CatalogGate.ready,
      AsyncData() || AsyncError() => _CatalogGate.missing,
      _ => gate.value,
    };
  }, fireImmediately: true);

  return GoRouter(
    initialLocation: Routes.loading,
    refreshListenable: gate,
    redirect: (context, state) {
      final location = state.matchedLocation;
      return switch (gate.value) {
        _CatalogGate.loading => null,
        _CatalogGate.missing => location == Routes.onboarding ? null : Routes.onboarding,
        _CatalogGate.ready =>
          location == Routes.onboarding || location == Routes.loading ? Routes.search : null,
      };
    },
    routes: [
      GoRoute(path: Routes.loading, builder: (_, _) => const _LoadingScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.search,
              builder: (_, _) => const SearchScreen(),
              routes: [
                GoRoute(
                  path: 'card/:id',
                  builder: (_, state) => CardDetailScreen(
                    oracleId: int.parse(state.pathParameters['id']!),
                    initialPrintingId: int.tryParse(state.uri.queryParameters['p'] ?? ''),
                  ),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.collection, builder: (_, _) => const CollectionScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.decks, builder: (_, _) => const DecksScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.lifetap, builder: (_, _) => const LifetapScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.more,
              builder: (_, _) => const MoreScreen(),
              routes: [
                GoRoute(path: 'settings', builder: (_, _) => const SettingsScreen()),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox.expand());
}
