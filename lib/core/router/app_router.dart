import 'dart:async';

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
import '../../features/guess_card/guess_screen.dart';
import '../../features/market_trends/trends_screen.dart';
import '../../features/scanner/scanner_screen.dart';
import '../../features/web_hub/browser_screen.dart';
import '../../features/web_hub/web_hub_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/players/player_detail_screen.dart';
import '../../features/players/players_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/settings/deck_tags_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/app_shell.dart';
import '../catalog_sync/catalog_providers.dart';

part 'app_router.g.dart';

abstract final class Routes {
  static const loading = '/loading';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const search = '/search';
  static const collection = '/collection';
  static const decks = '/decks';
  static const settings = '/settings';
  static const lifetap = '/home/lifetap';
  static const deckTags = '/settings/tags';
  static const players = '/home/players';
  static const trends = '/home/trends';
  static const webHub = '/home/web';
  static const guess = '/home/guess';
  static const browser = '/home/web/browse';
  static const game = '/game';
  static const scanner = '/scanner';

  /// Browser integrato sull'URL indicato (nella tab Home; da aprire con `context.go`,
  /// così si riusa la stessa pagina e le altre tab restano come sono).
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
  // Il logo animato resta almeno un attimo, così l'avvio non "lampeggia".
  var catalog = _CatalogGate.loading;
  var splashDone = false;
  void update() => gate.value = splashDone ? catalog : _CatalogGate.loading;
  final splash = Timer(kMinSplash, () {
    splashDone = true;
    update();
  });
  ref.onDispose(splash.cancel);
  ref.listen(catalogProvider, (_, next) {
    catalog = switch (next) {
      AsyncData(value: != null) => _CatalogGate.ready,
      AsyncData() || AsyncError() => _CatalogGate.missing,
      _ => catalog,
    };
    update();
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
          location == Routes.onboarding || location == Routes.loading ? Routes.home : null,
      };
    },
    routes: [
      GoRoute(path: Routes.loading, builder: (_, _) => const _LoadingScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      // Schermate a tutto schermo, fuori dalla barra di navigazione.
      GoRoute(path: Routes.game, builder: (_, _) => const GameScreen()),
      GoRoute(path: Routes.scanner, builder: (_, _) => const ScannerScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.home,
              builder: (_, _) => const HomeScreen(),
              routes: [
                _cardRoute(),
                GoRoute(path: 'lifetap', builder: (_, _) => const LifetapScreen()),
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
                GoRoute(
                  path: 'web',
                  builder: (_, _) => const WebHubScreen(),
                  routes: [
                    // Browser dentro la tab Home: la barra resta visibile e, cambiando tab,
                    // il sito resta aperto (es. EDHREC accanto al mazzo in costruzione).
                    GoRoute(
                      path: 'browse',
                      builder: (_, state) => BrowserScreen(
                        initialUri: Uri.parse(state.uri.queryParameters['url'] ?? 'https://scryfall.com'),
                      ),
                    ),
                  ],
                ),
                GoRoute(path: 'guess', builder: (_, _) => const GuessScreen()),
              ],
            ),
          ]),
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
            GoRoute(
              path: Routes.settings,
              builder: (_, _) => const SettingsScreen(),
              routes: [GoRoute(path: 'tags', builder: (_, _) => const DeckTagsScreen())],
            ),
          ]),
        ],
      ),
    ],
  );
}

/// Durata minima della schermata di caricamento.
const kMinSplash = Duration(milliseconds: 1400);

/// Schermata di caricamento: il logo (stessa posizione e misura della splash di sistema
/// di Android 12+) che si anima finché il catalogo non è pronto, con il nome sotto.
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppLogoPainter.backgroundColor,
        body: Stack(
          alignment: Alignment.center,
          children: [
            const AnimatedAppLogo(size: 288, scale: 0.68),
            Align(
              alignment: const Alignment(0, 0.55),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                builder: (context, t, child) => Opacity(
                  opacity: t,
                  child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
                ),
                child: const Text(
                  'Mana Vault',
                  style: TextStyle(
                    color: Color(0xFFE8E9EE),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
