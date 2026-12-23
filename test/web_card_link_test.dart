import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_companion/core/database/catalog/catalog_database.dart';
import 'package:mtg_companion/core/database/user/user_database.dart';
import 'package:mtg_companion/features/web_hub/data/web_card_link.dart';

import 'helpers.dart';

void main() {
  test('riconosce le pagine di una carta', () {
    expect(WebCardLink.parse(Uri.parse('https://edhrec.com/cards/sol-ring')), const EdhrecSlugLink('sol-ring'));
    expect(WebCardLink.parse(Uri.parse('https://edhrec.com/commanders/aesi-tyrant-of-gyre-strait/budget')),
        const EdhrecSlugLink('aesi-tyrant-of-gyre-strait'));
    expect(WebCardLink.parse(Uri.parse('https://edhrec.com/average-decks/aesi-tyrant-of-gyre-strait')),
        const EdhrecSlugLink('aesi-tyrant-of-gyre-strait'));
    expect(WebCardLink.parse(Uri.parse('https://edhrec.com/route/?cc=Sol%20Ring')), const CardNameLink('Sol Ring'));
    expect(WebCardLink.parse(Uri.parse('https://scryfall.com/card/cmm/412/sol-ring')), const SetNumberLink('cmm', '412'));
    expect(WebCardLink.parse(Uri.parse('https://edhrec.com/')), isNull);
    expect(WebCardLink.parse(Uri.parse('https://edhrec.com/top/week')), isNull);
    expect(WebCardLink.parse(Uri.parse('https://www.moxfield.com/decks/abc')), isNull);
  });

  group('catalogo', () {
    late CatalogDatabase db;
    setUpAll(() => db = CatalogDatabase.open(sampleCatalogDb));
    tearDownAll(() => db.close());

    Future<List<String>> names(WebCardLink link) async => [for (final c in await link.resolve(db)) c.name];

    test('slug EDHREC: carta, faccia frontale, coppia di partner, assente', () async {
      expect(await names(const EdhrecSlugLink('sol-ring')), ['Sol Ring']);
      expect(await names(const EdhrecSlugLink('bonecrusher-giant')), ['Bonecrusher Giant // Stomp']);
      expect(await names(const EdhrecSlugLink('aesi-tyrant-of-gyre-strait')), ['Aesi, Tyrant of Gyre Strait']);
      expect(await names(const EdhrecSlugLink('adrix-and-nev-twincasters-aesi-tyrant-of-gyre-strait')),
          ['Adrix and Nev, Twincasters', 'Aesi, Tyrant of Gyre Strait']);
      expect(await names(const EdhrecSlugLink('sol-rings')), isEmpty);
      expect(await names(const CardNameLink('Lightning Bolt')), ['Lightning Bolt']);
    });
  });

  test('copie di una carta per mazzo (escluso il forse)', () async {
    final user = UserDatabase(NativeDatabase.memory());
    addTearDown(user.close);
    final a = await user.createDeck('A', 'commander');
    final b = await user.createDeck('B', 'modern');
    const ring = CardRef(scryfallUuid: 's1', oracleUuid: 'o1', setCode: 'cmm', collectorNumber: '1');
    await user.addCardToDeck(a, ring);
    await user.addCardToDeck(b, ring, quantity: 2);
    await user.addCardToDeck(b, ring, board: DeckBoard.sideboard);
    await user.addCardToDeck(a, ring, board: DeckBoard.maybeboard);
    expect(await user.watchDeckCountsForOracle('o1').first, {a: 1, b: 3});
    expect(await user.watchDeckCountsForOracle('o2').first, isEmpty);
  });
}
