import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/providers.dart';
import 'package:mtg_companion/features/deckbuilder/deck_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('disposizione di mazzi e cartelle: 1-3 colonne, salvata nelle preferenze', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer make() => ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);

    final c1 = make();
    expect(c1.read(deckListColumnsProvider), 1);
    await c1.read(deckListColumnsProvider.notifier).set(3);
    expect(c1.read(deckListColumnsProvider), 3);
    await c1.read(deckListColumnsProvider.notifier).set(7);
    expect(c1.read(deckListColumnsProvider), 3);
    await c1.read(deckListColumnsProvider.notifier).set(2);
    c1.dispose();

    final c2 = make();
    expect(c2.read(deckListColumnsProvider), 2);
    c2.dispose();
  });
}
