import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/cards_search/card_detail_screen.dart';
import '../../features/cards_search/search_screen.dart';
import '../../features/collection/collection_screen.dart';
import '../../features/collection/list_detail_screen.dart';
import '../../features/deckbuilder/deck_detail_screen.dart';
import '../../features/deckbuilder/decks_screen.dart';
import '../../features/lifetap/game_screen.dart';
import '../../features/lifetap/lifetap_screen.dart';
import '../../features/market_trends/trends_screen.dart';
import '../../features/scanner/scanner_screen.dart';
import '../../features/web_hub/browser_screen.dart';
import '../../features/web_hub/web_hub_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/players/player_detail_screen.dart';
import '../../features/players/players_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/settings/deck_tags_screen.dart';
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
  static const deckTags = '/more/settings/tags';
  static const players = '/more/players';
  static const trends = '/more/trends';
  static const webHub = '/more/web';
  static const browser = '/browser';
  static const game = '/game';
  static const scanner = '/scanner';

  /// Browser integrato sull'URL indicato.
  static String browse(Uri uri) => '$browser?url=${Uri.encodeComponent(uri.toString())}';

  /// Scheda carta dentro la tab indicata da [base]; [printingId] seleziona la stampa iniziale.
  static String card(int oracleId, {int? printingId, String base = search}) =>
      '$base/card/$oracleId${printingId != null ? '?p=$printingId' : ''}';

  static String list(int listId) => '$collection/list/$listId';
  static String deck(int deckId) => '$decks/$deckId';
  static String player(int playerId) => '$players/$playerId';
}

/// Rotta della scheda carta, registrata in ogni tab che può aprirla.
GoRoute _cardRoute() => GoRoute(
      path: 'card/:id',
      builder: (_, state) => CardDetailScreen(
        oracleId: int.parse(state.pathParameters['id']!),
        initialPrintingId: int.tryParse(state.uri.queryParameters['p'] ?? ''),
      ),
    );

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
      // Schermate a tutto schermo, fuori dalla barra di navigazione.
      GoRoute(path: Routes.game, builder: (_, _) => const GameScreen()),
      GoRoute(path: Routes.scanner, builder: (_, _) => const ScannerScreen()),
      GoRoute(
        path: Routes.browser,
        builder: (_, state) => BrowserScreen(initialUri: Uri.parse(state.uri.queryParameters['url'] ?? 'https://scryfall.com')),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.search,
              builder: (_, _) => const SearchScreen(),
              routes: [_cardRoute()],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.collection,
              builder: (_, _) => const CollectionScreen(),
              routes: [
                _cardRoute(),
                GoRoute(
                  path: 'list/:id',
                  builder: (_, state) => ListDetailScreen(listId: int.parse(state.pathParameters['id']!)),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.decks,
              builder: (_, _) => const DecksScreen(),
              routes: [
                _cardRoute(),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => DeckDetailScreen(deckId: int.parse(state.pathParameters['id']!)),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.lifetap, builder: (_, _) => const LifetapScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.more,
              builder: (_, _) => const MoreScreen(),
              routes: [
                _cardRoute(),
                GoRoute(
                  path: 'settings',
                  builder: (_, _) => const SettingsScreen(),
                  routes: [GoRoute(path: 'tags', builder: (_, _) => const DeckTagsScreen())],
                ),
                GoRoute(
                  path: 'players',
                  builder: (_, _) => const PlayersScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (_, state) => PlayerDetailScreen(playerId: int.parse(state.pathParameters['id']!)),
                    ),
                  ],
                ),
                GoRoute(path: 'trends', builder: (_, _) => const TrendsScreen()),
                GoRoute(path: 'web', builder: (_, _) => const WebHubScreen()),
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
