import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:mtg_companion/core/l10n/generated/app_localizations.dart';
import 'package:mtg_companion/core/providers.dart';
import 'package:mtg_companion/features/cards_search/data/card_search_repository.dart';
import 'package:mtg_companion/features/cards_search/data/search_query.dart';
import 'package:mtg_companion/features/cards_search/search_providers.dart';
import 'package:mtg_companion/features/cards_search/widgets/filters_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Il pannello filtri si apre e le condizioni di testo e i tipi a tre stati finiscono
/// nella ricerca applicata.
void main() {
  testWidgets('pannello filtri: condizioni di testo, esclusioni e tipi esclusi', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    // Database sincrono: quello in background non avanza nel tempo finto dei test di widget.
    final db = CatalogDatabase(NativeDatabase(sampleCatalogDb, enableMigrations: false));
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      cardSearchRepositoryProvider.overrideWith((ref) async => CardSearchRepository(db)),
    ]);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(onPressed: () => showFiltersSheet(context), child: const Text('open')),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final list = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.byKey(const ValueKey('textRule0')), 200, scrollable: list);
    await tester.enterText(find.byKey(const ValueKey('textRule0')), 'counter');
    await tester.pump();
    await tester.ensureVisible(find.text('Condizione'));
    await tester.tap(find.text('Condizione'));
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('textRule1')), '"deals 3 damage"');
    await tester.pump();
    expect(find.text('Almeno una (O)'), findsOneWidget);
    await tester.ensureVisible(find.text('Almeno una (O)'));
    await tester.tap(find.text('Almeno una (O)'));
    await tester.pump();

    // Istantaneo: un tocco richiede, due escludono.
    final instant = find.widgetWithText(FilterChip, 'Istantaneo');
    await tester.scrollUntilVisible(instant, -200, scrollable: list);
    await tester.ensureVisible(instant);
    await tester.pumpAndSettle();
    await tester.tap(instant);
    await tester.pump();
    await tester.tap(instant);
    await tester.pump();

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    final q = container.read(searchQueryControllerProvider);
    expect(q.textRules, const [TextRule('counter'), TextRule('"deals 3 damage"')]);
    expect(q.textMode, MatchMode.any);
    expect((q.types, q.excludedTypes), (0, CardType.instant.bit));

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await db.close();
  });
}
