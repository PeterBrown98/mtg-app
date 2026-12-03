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
  String get rename => 'Rename';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String deleteListConfirm(String name) {
    return 'Delete the list “$name” and all its cards?';
  }

  @override
  String get collectionValue => 'Collection value';

  @override
  String cardsAndUnique(int cards, int unique) {
    final intl.NumberFormat cardsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String cardsString = cardsNumberFormat.format(cards);
    final intl.NumberFormat uniqueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String uniqueString = uniqueNumberFormat.format(unique);

    return '$cardsString cards · $uniqueString unique';
  }

  @override
  String cardsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get cardsWord => 'cards';

  @override
  String get statistics => 'Statistics';

  @override
  String get sortRecent => 'Recently added';

  @override
  String get sortValue => 'Value';

  @override
  String get listEmpty =>
      'Empty list.\nAdd cards from a card\'s page in Search.';

  @override
  String get filterInList => 'Filter by name…';

  @override
  String get cardNotFound => 'Card not found';

  @override
  String get finish => 'Finish';

  @override
  String get finishEtched => 'Etched';

  @override
  String get condition => 'Condition';

  @override
  String get conditionNm => 'Near Mint';

  @override
  String get conditionEx => 'Excellent';

  @override
  String get conditionGd => 'Good';

  @override
  String get conditionLp => 'Light Played';

  @override
  String get conditionPl => 'Played';

  @override
  String get conditionPo => 'Poor';

  @override
  String get language => 'Language';

  @override
  String get byRarity => 'By rarity';

  @override
  String get bySet => 'By set';

  @override
  String get decksEmptyHint =>
      'No decks yet.\nCreate one with the button below.';

  @override
  String get deckEmptyHint =>
      'Empty deck.\nAdd cards with the button below or import a list from the menu.';

  @override
  String get deckCards => 'Cards';

  @override
  String get groupBy => 'Group by';

  @override
  String get groupType => 'Type';

  @override
  String get groupCategory => 'Category';

  @override
  String get typeOther => 'Other';

  @override
  String manaValueN(String value) {
    return 'Mana value $value';
  }

  @override
  String get colorWhite => 'White';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorRed => 'Red';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorMulticolor => 'Multicolor';

  @override
  String get noCategory => 'Uncategorized';

  @override
  String get boardCommander => 'Commander';

  @override
  String get boardMain => 'Main deck';

  @override
  String get boardSideboard => 'Sideboard';

  @override
  String get boardMaybeboard => 'Maybeboard';

  @override
  String get ownedExact => 'You own this printing';

  @override
  String get ownedOther => 'You own another printing';

  @override
  String get ownedMissing => 'Missing';

  @override
  String missingToComplete(int count, String cost) {
    return '$count cards missing · about $cost to complete';
  }

  @override
  String missingCopies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missing',
      one: '1 missing',
    );
    return '$_temp0';
  }

  @override
  String deckIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count format rules issues',
      one: '1 format rules issue',
    );
    return '$_temp0';
  }

  @override
  String issueDeckSize(int count, int expected) {
    return 'The deck has $count cards, $expected required';
  }

  @override
  String issueSideboard(int count, int expected) {
    return 'The sideboard has $count cards (max $expected)';
  }

  @override
  String get issueNoCommander =>
      'No commander: move one to the Commander section';

  @override
  String issueTooManyCopies(String name, int count, int max) {
    return '$name: $count copies (max $max)';
  }

  @override
  String issueNotLegal(String name) {
    return '$name is not legal in this format';
  }

  @override
  String issueOutsideIdentity(String name) {
    return '$name is outside the commander\'s color identity';
  }

  @override
  String moveTo(String board) {
    return 'Move to $board';
  }

  @override
  String get setCategory => 'Set category';

  @override
  String get setAsCover => 'Use as cover';

  @override
  String get setAsCommander => 'Add as commander';

  @override
  String get removeFromDeck => 'Remove from deck';

  @override
  String get addCards => 'Add cards';

  @override
  String get onlyCommanderIdentity => 'Only cards in the commander\'s identity';

  @override
  String onlyLegalIn(String format) {
    return 'Only cards legal in $format';
  }

  @override
  String get importText => 'Import text list';

  @override
  String get importTextHint => '1 Sol Ring (CMM) 410\n1 Command Tower\n…';

  @override
  String get importAction => 'Import';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards imported',
      one: '1 card imported',
    );
    return '$_temp0';
  }

  @override
  String get importNotFound => 'Unrecognized lines:';

  @override
  String get exportText => 'Copy as text';

  @override
  String get deckCopied => 'List copied to clipboard';

  @override
  String deleteDeckConfirm(String name) {
    return 'Delete the deck “$name”?';
  }

  @override
  String get manaCurve => 'Mana curve';

  @override
  String averageManaValue(String value) {
    return 'Average mana value: $value';
  }

  @override
  String get colorBalance => 'Colors';

  @override
  String get colorPips => 'Symbols in costs';

  @override
  String get colorSources => 'Sources (lands)';

  @override
  String get importCsv => 'Import CSV (Moxfield, ManaBox…)';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get settingsData => 'Your data';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupExportHint =>
      'Collection, lists and decks in a JSON file to save or send';

  @override
  String get backupRestore => 'Restore backup';

  @override
  String get backupRestoreHint => 'Replaces all current data with a backup';

  @override
  String get backupRestoreConfirm =>
      'All current lists and decks will be replaced by the backup. Continue?';

  @override
  String get backupRestoreAction => 'Restore';

  @override
  String backupRestored(int lists, int decks) {
    return 'Backup restored: $lists lists and $decks decks';
  }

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
