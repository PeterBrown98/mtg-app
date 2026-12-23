import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:mtg_companion/core/l10n/generated/app_localizations.dart';
import 'package:mtg_companion/core/providers.dart';
import 'package:mtg_companion/features/cards_search/data/card_search_repository.dart';
import 'package:mtg_companion/features/cards_search/search_providers.dart';
import 'package:mtg_companion/features/guess_card/data/guess_repository.dart';
import 'package:mtg_companion/features/guess_card/guess_providers.dart';
import 'package:mtg_companion/features/guess_card/guess_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// La schermata del gioco: si tenta una carta dai suggerimenti, compare la riga con gli indizi,
/// la partita si salva e si può arrendersi.
void main() {
  testWidgets('indovina la carta: tentativo, indizi e resa', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'guess.settings': '{"pool":null,"attempts":15,"hintEvery":1}'});
    final prefs = await SharedPreferences.getInstance();
    final db = CatalogDatabase(NativeDatabase(sampleCatalogDb, enableMigrations: false));
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      cardSearchRepositoryProvider.overrideWith((ref) async => CardSearchRepository(db)),
      guessRepositoryProvider.overrideWith((ref) async => GuessRepository(db, random: Random(3))),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: const GuessScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final target = container.read(guessGameProvider).value!.session!.target;

    // Si tenta una carta diversa da quella nascosta.
    final guessName = target.name == 'Sol Ring' ? 'Counterspell' : 'Sol Ring';
    await tester.enterText(find.byType(TextField), guessName.substring(0, 5));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text(guessName).last);
    await tester.pumpAndSettle();

    expect(find.byType(GuessRow), findsOneWidget);
    expect(find.byType(GuessTile), findsNWidgets(8));
    expect(prefs.getString('guess.game'), contains('"guesses":['));
    // Con un aiuto a ogni errore l'illustrazione è già sbloccata.
    expect(container.read(guessGameProvider).value!.session!.hintsUnlocked, 1);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arrenditi').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Arrenditi'));
    await tester.pumpAndSettle();
    expect(find.text('Era questa la carta'), findsOneWidget);
    expect(container.read(guessStatsProvider).played, 1);
    await db.close();
  });
}
