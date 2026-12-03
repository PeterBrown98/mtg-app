// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MTG Companion';

  @override
  String get navSearch => 'Search';

  @override
  String get navCollection => 'Collection';

  @override
  String get navDecks => 'Decks';

  @override
  String get navLifetap => 'Game';

  @override
  String get navMore => 'More';

  @override
  String get onboardingTitle => 'Welcome';

  @override
  String get onboardingSubtitle =>
      'To work offline, the app downloads the full card catalog with prices and translations once. After that it updates itself.';

  @override
  String get onboardingChecking => 'Checking for the latest version…';

  @override
  String onboardingDownloading(String received, String total) {
    return 'Downloading catalog: $received of $total';
  }

  @override
  String get onboardingInstalling => 'Installing and verifying…';

  @override
  String get onboardingFailed =>
      'Download failed. Check your connection and try again.';

  @override
  String get onboardingRetry => 'Retry';

  @override
  String get onboardingStart => 'Download catalog';

  @override
  String get appUpdateRequired =>
      'The available catalog requires a newer version of the app.';

  @override
  String get searchHint => 'Search for a card…';

  @override
  String searchResultsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString cards',
      one: '1 card',
      zero: 'No cards',
    );
    return '$_temp0';
  }

  @override
  String get searchNoResults =>
      'No cards found.\nTry changing your search or filters.';

  @override
  String get searchClearFilters => 'Clear filters';

  @override
  String get viewGrid => 'Grid';

  @override
  String get viewList => 'List';

  @override
  String get sortTitle => 'Sort by';

  @override
  String get sortRelevance => 'Relevance';

  @override
  String get sortName => 'Name';

  @override
  String get sortCmc => 'Mana value';

  @override
  String get sortPriceAsc => 'Price: low to high';

  @override
  String get sortPriceDesc => 'Price: high to low';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get filtersReset => 'Reset';

  @override
  String filtersApply(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $countString cards',
      one: 'Show 1 card',
      zero: 'No cards',
    );
    return '$_temp0';
  }

  @override
  String get filterColors => 'Colors';

  @override
  String get colorMatchExact => 'Exactly';

  @override
  String get colorMatchIncluding => 'Including';

  @override
  String get colorMatchAtMost => 'At most';

  @override
  String get filterColorless => 'Colorless';

  @override
  String get filterIdentity => 'Color identity';

  @override
  String get filterIdentityHint =>
      'Cards playable in a Commander deck with these colors';

  @override
  String get filterTypes => 'Type';

  @override
  String get typeCreature => 'Creature';

  @override
  String get typeInstant => 'Instant';

  @override
  String get typeSorcery => 'Sorcery';

  @override
  String get typeArtifact => 'Artifact';

  @override
  String get typeEnchantment => 'Enchantment';

  @override
  String get typePlaneswalker => 'Planeswalker';

  @override
  String get typeLand => 'Land';

  @override
  String get typeBattle => 'Battle';

  @override
  String get typeLegendary => 'Legendary';

  @override
  String get filterSubtype => 'Subtype or word in type line';

  @override
  String get filterSubtypeHint => 'e.g. Goblin, Equipment';

  @override
  String get filterCmc => 'Mana value';

  @override
  String get filterRarity => 'Rarity';

  @override
  String get rarityCommon => 'Common';

  @override
  String get rarityUncommon => 'Uncommon';

  @override
  String get rarityRare => 'Rare';

  @override
  String get rarityMythic => 'Mythic';

  @override
  String get raritySpecial => 'Special';

  @override
  String get filterSet => 'Set';

  @override
  String get filterAny => 'Any';

  @override
  String get filterSetSearch => 'Search set…';

  @override
  String get filterFormat => 'Legal in';

  @override
  String get filterOracleText => 'Card text';

  @override
  String get filterOracleTextHint => 'e.g. draw a card';

  @override
  String get filterPrice => 'Price (cheapest printing)';

  @override
  String get priceMin => 'Min €';

  @override
  String get priceMax => 'Max €';

  @override
  String detailPrints(int count) {
    return 'Printings ($count)';
  }

  @override
  String get detailPrices => 'Cardmarket prices';

  @override
  String get priceNonFoil => 'Regular';

  @override
  String get priceFoil => 'Foil';

  @override
  String get detailLegality => 'Legality';

  @override
  String get legalityLegal => 'Legal';

  @override
  String get legalityNotLegal => 'Not legal';

  @override
  String get legalityRestricted => 'Restricted';

  @override
  String detailOwned(int total) {
    return 'In your collection: $total';
  }

  @override
  String detailOwnedExact(int exact) {
    return '$exact of this printing';
  }

  @override
  String detailInWishlist(int count) {
    return 'In wishlist: $count';
  }

  @override
  String get addCollection => 'Collection';

  @override
  String get addWishlist => 'Wishlist';

  @override
  String get addToDeck => 'Deck';

  @override
  String get addToDeckSoon => 'Available with the deckbuilder (Phase 3)';

  @override
  String get addedToCollection => 'Added to collection';

  @override
  String get addedToWishlist => 'Added to wishlist';

  @override
  String get flipCard => 'Flip card';

  @override
  String detailArtist(String artist) {
    return 'Illustrated by $artist';
  }

  @override
  String loyalty(String value) {
    return 'Loyalty $value';
  }

  @override
  String defense(String value) {
    return 'Defense $value';
  }

  @override
  String get reservedList => 'Reserved List';

  @override
  String get gameChanger => 'Game Changer';

  @override
  String get openLinkFailed => 'Could not open the link';

  @override
  String get addToEllipsis => 'Add to deck or list…';

  @override
  String addToTitle(String name) {
    return 'Add “$name” to';
  }

  @override
  String addedTo(String name) {
    return 'Added to $name';
  }

  @override
  String get sectionDecks => 'Decks';

  @override
  String get sectionLists => 'Lists';

  @override
  String get newList => 'New list';

  @override
  String get newDeck => 'New deck';

  @override
  String get listName => 'List name';

  @override
  String get deckName => 'Deck name';

  @override
  String get deckFormat => 'Format';

  @override
  String get formatCasual => 'Casual';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get previewOpen => 'Open card';

  @override
  String catalogSummary(int cards, int printings) {
    final intl.NumberFormat cardsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String cardsString = cardsNumberFormat.format(cards);
    final intl.NumberFormat printingsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String printingsString = printingsNumberFormat.format(printings);

    return '$cardsString cards · $printingsString printings';
  }

  @override
  String get listCollection => 'Collection';

  @override
  String get listWishlist => 'Wishlist';

  @override
  String get listTrade => 'Trade';

  @override
  String get collectionComingSoon =>
      'Collection and list management is coming in Phase 3.';

  @override
  String get decksEmpty =>
      'No decks yet. The deckbuilder is coming in Phase 3.';

  @override
  String get lifetapComingSoon =>
      'The 2-6 player life counter is coming in Phase 4.';

  @override
  String get moreTrends => 'Price trends';

  @override
  String get moreWebHub => 'MTG sites';

  @override
  String get moreSettings => 'Settings';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsUiLanguage => 'Interface';

  @override
  String get settingsCardLanguage => 'Card data';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsCatalog => 'Card catalog';

  @override
  String get catalogVersion => 'Version';

  @override
  String get catalogDataDate => 'Scryfall data from';

  @override
  String get catalogContents => 'Contents';

  @override
  String get catalogCheckUpdates => 'Check for updates';

  @override
  String get catalogUpToDate => 'The catalog is up to date.';

  @override
  String get catalogUpdated => 'Catalog updated.';

  @override
  String get catalogChecking => 'Checking…';

  @override
  String catalogDownloading(int percent) {
    return 'Downloading $percent%';
  }

  @override
  String get catalogInstalling => 'Installing…';

  @override
  String catalogError(String error) {
    return 'Error: $error';
  }

  @override
  String get settingsAbout => 'About';

  @override
  String get aboutDisclaimer =>
      'MTG Companion is unofficial Fan Content permitted under the Fan Content Policy. Not approved/endorsed by Wizards of the Coast. Portions of the materials used are property of Wizards of the Coast. ©Wizards of the Coast LLC. Card data and images provided by Scryfall.';

  @override
  String get aboutLicenses => 'Open source licenses';
}
