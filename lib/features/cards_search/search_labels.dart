import '../../core/l10n/l10n.dart';
import 'data/search_query.dart';

extension SearchLabels on AppLocalizations {
  String cardType(CardType type) => switch (type) {
        CardType.creature => typeCreature,
        CardType.instant => typeInstant,
        CardType.sorcery => typeSorcery,
        CardType.artifact => typeArtifact,
        CardType.enchantment => typeEnchantment,
        CardType.planeswalker => typePlaneswalker,
        CardType.land => typeLand,
        CardType.battle => typeBattle,
        CardType.legendary => typeLegendary,
      };

  String rarity(Rarity rarity) => switch (rarity) {
        Rarity.common => rarityCommon,
        Rarity.uncommon => rarityUncommon,
        Rarity.rare => rarityRare,
        Rarity.mythic => rarityMythic,
        Rarity.special => raritySpecial,
      };

  /// Rarità come scritta da Scryfall ("common", "bonus"…).
  String rarityName(String? name) => switch (name) {
        'common' => rarityCommon,
        'uncommon' => rarityUncommon,
        'rare' => rarityRare,
        'mythic' => rarityMythic,
        _ => raritySpecial,
      };

  String sort(SearchSort sort) => switch (sort) {
        SearchSort.relevance => sortRelevance,
        SearchSort.name => sortName,
        SearchSort.cmc => sortCmc,
        SearchSort.priceAsc => sortPriceAsc,
        SearchSort.priceDesc => sortPriceDesc,
      };

  String colorMatch(ColorMatch match) => switch (match) {
        ColorMatch.exact => colorMatchExact,
        ColorMatch.including => colorMatchIncluding,
        ColorMatch.atMost => colorMatchAtMost,
      };
}
