// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mana Vault';

  @override
  String get navSearch => 'Search';

  @override
  String get navCollection => 'Collection';

  @override
  String get navDecks => 'Decks';

  @override
  String get navLifetap => 'Game';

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
  String get filterSubtypeHint => 'e.g. Goblin, Elf (comma = either)';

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
  String get filterOracleTextHint =>
      'Words in any order, \"in quotes\" for an exact phrase. The button on the left switches between contains (+) and doesn\'t contain (−).';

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
  String get groupCategory => 'Tag';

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
  String get noCategory => 'Untagged';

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
  String get counterPoison => 'Poison';

  @override
  String get counterCommanderTax => 'Commander tax';

  @override
  String get counterEnergy => 'Energy';

  @override
  String get counterExperience => 'Experience';

  @override
  String get counterRad => 'Rad';

  @override
  String get counterStorm => 'Storm';

  @override
  String get counters => 'Counters';

  @override
  String get commanderDamage => 'Commander damage';

  @override
  String get commanderDamageHint =>
      'Track damage taken from each commander (21 = loss)';

  @override
  String commanderDamageFrom(String name) {
    return 'From $name';
  }

  @override
  String get commanderDamageLethal => '21 or more: defeated';

  @override
  String get gameStatus => 'Game status';

  @override
  String get monarch => 'Monarch';

  @override
  String get initiative => 'Initiative';

  @override
  String get lethal => 'Lethal';

  @override
  String get rollDie => 'Roll a die';

  @override
  String get flipCoin => 'Flip a coin';

  @override
  String get coinHeads => 'Heads';

  @override
  String get coinTails => 'Tails';

  @override
  String get firstPlayer => 'Who goes first?';

  @override
  String get dayNightStart => 'Enable day/night';

  @override
  String get dayNightIsDay => 'It\'s day · tap for night';

  @override
  String get dayNightIsNight => 'It\'s night · tap for day';

  @override
  String get undo => 'Undo last action';

  @override
  String get restartGame => 'Restart';

  @override
  String get restartGameConfirm =>
      'Reset everyone to starting life and clear counters?';

  @override
  String get endGame => 'End game';

  @override
  String get endGameConfirm => 'End the current game?';

  @override
  String playerN(int n) {
    return 'Player $n';
  }

  @override
  String get startingLife => 'Starting life';

  @override
  String get custom => 'Other';

  @override
  String get gameInProgress => 'Game in progress';

  @override
  String playersCount(int count) {
    return '$count players';
  }

  @override
  String startedAt(String time) {
    return 'started at $time';
  }

  @override
  String get resumeGame => 'Resume game';

  @override
  String get playersLabel => 'Players';

  @override
  String get startGame => 'Start game';

  @override
  String get newGame => 'New game';

  @override
  String get lifetapHelp =>
      'In game: tap the left or right half of a player for −1/+1, hold for repeated ±5. The «…» button opens counters, commander damage, monarch and initiative. The center button opens dice, coin, day/night and undo; hold it to exit (the game stays saved).';

  @override
  String get trendWinners => 'Winners';

  @override
  String get trendLosers => 'Losers';

  @override
  String get trend24h => '24 hours';

  @override
  String get trend7d => '7 days';

  @override
  String get trend30d => '30 days';

  @override
  String get trendNoData =>
      'Price history is still building up: the first trends will appear after a couple of daily catalog updates.';

  @override
  String get trendEmpty => 'No changes with these filters.';

  @override
  String get moreTrendsHint =>
      'Cards rising and falling the most on Cardmarket';

  @override
  String get moreWebHubHint =>
      'EDHREC, Moxfield, Cardmarket and more in the built-in browser';

  @override
  String get siteEdhrec => 'Commander stats and recommendations';

  @override
  String get siteMoxfield => 'Deckbuilder and community decks';

  @override
  String get siteArchidekt => 'Visual deckbuilder';

  @override
  String get siteGoldfish => 'Metagame and prices';

  @override
  String get siteCardmarket => 'Buy and sell cards in Europe';

  @override
  String get siteCardtrader => 'Card marketplace';

  @override
  String get siteScryfall => 'Advanced card search';

  @override
  String get copyUrl => 'Copy link';

  @override
  String get urlCopied => 'Link copied';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get close => 'Close';

  @override
  String get scanner => 'Card scanner';

  @override
  String get scannerHint =>
      'Recognize a card with the camera and add it right away';

  @override
  String get scannerInstructions =>
      'Frame the card inside the box. For recent cards the set code and number at the bottom left are enough.';

  @override
  String cameraError(String error) {
    return 'Camera unavailable: $error';
  }

  @override
  String get scanAgain => 'Scan again';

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
      'Collection, lists, decks and players (with photos and audio) in a .zip file to save or send';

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
      'Mana Vault is unofficial Fan Content permitted under the Fan Content Policy. Not approved/endorsed by Wizards of the Coast. Portions of the materials used are property of Wizards of the Coast. ©Wizards of the Coast LLC. Card data and images provided by Scryfall.';

  @override
  String get aboutLicenses => 'Open source licenses';

  @override
  String get deckTags => 'Deck tags';

  @override
  String get deckTagsHint => 'Tags offered for the cards of every deck';

  @override
  String get settingsDecks => 'Decks';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get newTag => 'New tag';

  @override
  String deleteTagConfirm(String name) {
    return 'Remove “$name” from the list? Cards that use it keep it.';
  }

  @override
  String get deckTagsReorderHint => 'Press and drag to reorder.';

  @override
  String get inDeck => 'In deck';

  @override
  String get inCollection => 'In collection';

  @override
  String ownedSummary(int total, int exact) {
    return '$total · $exact of this printing';
  }

  @override
  String get changePrinting => 'Change printing';

  @override
  String get openCardDetail => 'Full card details';

  @override
  String get viewAsGrid => 'Show as grid';

  @override
  String get viewAsList => 'Show as list';

  @override
  String get issueCardOutsideIdentity =>
      'Outside the commander\'s color identity';

  @override
  String get issueCardNotLegal => 'Not legal in this format';

  @override
  String issueCardTooManyCopies(int count, int max) {
    return '$count copies in the deck, maximum $max';
  }

  @override
  String get ownedShortExact => 'owned';

  @override
  String get ownedShortOther => 'other printing';

  @override
  String get ownedShortMissing => 'missing';

  @override
  String get ownershipLegend =>
      'Green: you own this printing · Yellow: you own the card in another printing · Red: missing';

  @override
  String deckCardCount(int count, int expected) {
    return '$count / $expected cards';
  }

  @override
  String deckIssuesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issues',
      one: '1 issue',
    );
    return '$_temp0';
  }

  @override
  String trendNoDataSince(String date) {
    return 'Price history started on $date. Scryfall updates prices once a day: the first changes will appear after the next update.';
  }

  @override
  String trendShortHistory(String date) {
    return 'Price history since $date: until it covers the selected interval, changes are measured from that day.';
  }

  @override
  String get scannerNoText =>
      'No text read: move closer and hold the card still.';

  @override
  String get scannerNoCode => 'Text read, but no set code or name found.';

  @override
  String scannerReadNotFound(String text) {
    return 'Read $text: no matching card';
  }

  @override
  String scannerError(String error) {
    return 'Read error: $error';
  }

  @override
  String get players => 'Players';

  @override
  String get playersHint =>
      'Profiles with decks, images and phrases for Lifetap';

  @override
  String get playersEmpty =>
      'Add your friends: photo, decks they play, images and phrases to use in game.';

  @override
  String get newPlayer => 'New player';

  @override
  String get playerName => 'Player name';

  @override
  String playerSummary(int decks, int images, int phrases) {
    return '$decks decks · $images images · $phrases phrases';
  }

  @override
  String deletePlayerConfirm(String name) {
    return 'Delete \"$name\" with decks, images and phrases?';
  }

  @override
  String get fromGallery => 'From gallery';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get playerDecks => 'Decks';

  @override
  String get playerImages => 'Images';

  @override
  String get playerPhrases => 'Phrases';

  @override
  String get playerDecksEmpty =>
      'Add the decks they play: in game the panel will show their art.';

  @override
  String get playerImagesEmpty =>
      'Add images (faces, reactions…) split into positive, negative and neutral.';

  @override
  String get playerPhrasesEmpty =>
      'Add phrases spoken by the phone voice or recorded with the microphone.';

  @override
  String get newPlayerDeck => 'New deck';

  @override
  String get addImages => 'Add images';

  @override
  String get newPhrase => 'New phrase';

  @override
  String get editPhrase => 'Edit phrase';

  @override
  String get deckNeverUsed => 'Never used in a game';

  @override
  String deckUsedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used $count times',
      one: 'Used once',
    );
    return '$_temp0';
  }

  @override
  String get moments => 'Moments';

  @override
  String get filterAll => 'All';

  @override
  String get deleteImageConfirm =>
      'Delete the image? Linked phrases stay, without an image.';

  @override
  String get deletePhraseConfirm => 'Delete the phrase?';

  @override
  String deletePlayerDeckConfirm(String name) {
    return 'Remove the deck \"$name\" from the player?';
  }

  @override
  String get audioPhrase => 'Audio';

  @override
  String get audioReady => 'Audio ready';

  @override
  String get phraseVoice => 'Voice';

  @override
  String get phraseText => 'What they say';

  @override
  String get phraseCaption => 'Caption (optional)';

  @override
  String get record => 'Record';

  @override
  String get stopRecording => 'Stop';

  @override
  String get importAudio => 'Load file';

  @override
  String get listen => 'Listen';

  @override
  String get micPermissionDenied =>
      'Microphone permission is needed to record.';

  @override
  String get none => 'None';

  @override
  String get playerVoice => 'Voice';

  @override
  String get playerVoiceHint =>
      'Voice, pitch and speed used to read their phrases.';

  @override
  String get voicePitch => 'Pitch';

  @override
  String get voiceRate => 'Speed';

  @override
  String get voiceTestText => 'Test phrase';

  @override
  String get voiceSample => 'Oh my, what a hit!';

  @override
  String get pickCardArt => 'Search card';

  @override
  String get addPartner => 'Add partner';

  @override
  String get partner => 'Partner';

  @override
  String get fromMyDecks => 'From my decks';

  @override
  String get noDecksYet => 'You have not created any decks yet.';

  @override
  String linkedToDeck(String name) {
    return 'Linked to \"$name\"';
  }

  @override
  String get momentAny => 'Any';

  @override
  String get momentGameStart => 'Game start';

  @override
  String get momentTurnStart => 'Turn start';

  @override
  String get momentCommanderDealt => 'Deals commander damage';

  @override
  String get momentCommanderTaken => 'Takes commander damage';

  @override
  String get momentNearDeath => 'Near death';

  @override
  String get momentEliminated => 'Eliminated';

  @override
  String get momentEliminates => 'Eliminates an opponent';

  @override
  String get momentMonarch => 'Monarch / initiative';

  @override
  String get momentVictory => 'Victory';

  @override
  String get whoPlays => 'Who plays';

  @override
  String get whoPlaysHint =>
      'Create player profiles to get photos, decks and phrases in game.';

  @override
  String get guestPlayer => 'Guest';

  @override
  String get tapToChoosePlayer => 'Tap to choose the player';

  @override
  String get noDeck => 'No deck';

  @override
  String get turnTracking => 'Track turns';

  @override
  String get turnTrackingHint =>
      'Highlights the active player and attributes damage and eliminations';

  @override
  String turnN(int n) {
    return 'Turn $n';
  }

  @override
  String get endTurn => 'Pass';

  @override
  String get startTurn => 'I start';

  @override
  String get dealDamage => 'Deal';

  @override
  String commanderDamageTotal(int total, int lethal) {
    return 'Total from this commander: $total / $lethal';
  }

  @override
  String get reactions => 'Reactions';

  @override
  String get reactionsOn => 'Player faces and phrases on';

  @override
  String get reactionsMuted => 'Muted';

  @override
  String get settingsGame => 'Game';

  @override
  String get reactionsHint =>
      'During the game, a player\'s face sometimes appears with one of their phrases. One reaction at a time.';

  @override
  String get reactionFrequency => 'Reaction frequency';

  @override
  String get frequencyOff => 'Off';

  @override
  String get frequencyRare => 'Rare (1 in 5)';

  @override
  String get frequencyNormal => 'Normal (1 in 3)';

  @override
  String get frequencyOften => 'Often (1 in 2)';

  @override
  String get frequencyAlways => 'Always';

  @override
  String get reactionSpecialAlways => 'Special moments always';

  @override
  String get reactionSpecialAlwaysHint =>
      'Eliminations and victory always get a reaction';

  @override
  String get reactionCooldown => 'Minimum pause between reactions';

  @override
  String secondsShort(int s) {
    return '$s s';
  }

  @override
  String get nearDeathThreshold => '\"Near death\" threshold';

  @override
  String get thresholdAuto => 'Automatic';

  @override
  String voiceNamed(String code) {
    return 'Voice $code';
  }

  @override
  String get voiceMale => 'male';

  @override
  String get voiceFemale => 'female';

  @override
  String get voiceOffline => 'offline';

  @override
  String get voiceOnline => 'needs internet';

  @override
  String get voicesUnavailable => 'No voices found for this language.';

  @override
  String get voicesInstallHint =>
      'More voices: Android settings → Text-to-speech → Speech Services by Google → Install voice data.';

  @override
  String get voiceUseDefault => 'App default voice';

  @override
  String get voicePhoneDefault => 'Phone voice';

  @override
  String get defaultVoice => 'Default voice';

  @override
  String get defaultVoiceHint => 'Used by players who have not chosen a voice';

  @override
  String get momentDamageDealt => 'Deals damage';

  @override
  String get momentDamageTaken => 'Takes damage';

  @override
  String get momentLifeGained => 'Gains life';

  @override
  String get moodPositive => 'Positive';

  @override
  String get moodNegative => 'Negative';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodCategory => 'Category';

  @override
  String imageMoodTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Category of the $count images',
      one: 'Image category',
    );
    return '$_temp0';
  }

  @override
  String get phraseTargetAgainst => 'Against';

  @override
  String get phraseTargetFrom => 'From';

  @override
  String get phraseTargetAnyone => 'Anyone';

  @override
  String get phraseTargetHint =>
      'With a player chosen, the phrase plays only when it happens with them, and more often than the others.';

  @override
  String get reactionsInfo => 'How it works';

  @override
  String get infoImagesTitle => 'Images: three categories';

  @override
  String get infoImagesBody =>
      'Each image is positive, negative or neutral. When something happens in the game, a random image of the moment\'s category appears; if there is none, the profile photo.';

  @override
  String get infoPhrasesTitle => 'Phrases: tied to moments';

  @override
  String get infoPhrasesBody =>
      'Each phrase has one or more moments. \"Any\" is the wildcard, used when a moment has nothing specific.';

  @override
  String get infoTargetTitle => 'Against / From';

  @override
  String get infoTargetBody =>
      'In moments involving another player (damage, eliminations) a phrase can have a target: it plays only with that player, and more often than generic phrases.';

  @override
  String get infoGameTitle => 'In game';

  @override
  String get infoGameBody =>
      'Life changes are evaluated 2 seconds after the last tap. Every player involved may show their face, but only one speaks. Regular damage is attributed to the active player, so tracking turns helps.';

  @override
  String get navHome => 'Home';

  @override
  String get seeAll => 'See all';

  @override
  String get yourDecks => 'Your decks';

  @override
  String get homeGameHint => 'Set up the table: players, decks and life.';

  @override
  String homeGameLast(int players, int life) {
    return 'Same as last time: $players players, $life life';
  }

  @override
  String get homeGameSetup => 'Set up';

  @override
  String get homeScanner => 'Scanner';

  @override
  String get homeTrends => 'Trends';

  @override
  String get homeMarket => 'Market today';

  @override
  String get paletteNotte => 'Night';

  @override
  String get paletteIsola => 'Island';

  @override
  String get palettePalude => 'Swamp';

  @override
  String get paletteMontagna => 'Mountain';

  @override
  String get paletteForesta => 'Forest';

  @override
  String get palettePianura => 'Plains';

  @override
  String selectedCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get moveSelection => 'Move';

  @override
  String removeSelectedConfirm(int count) {
    return 'Remove $count cards from the deck?';
  }

  @override
  String get tagSelectionHint =>
      'Tap a tag to add it to all selected cards, tap again to remove it.';

  @override
  String get trendSortRelevance => 'Relevance';

  @override
  String get trendSortRelevanceHint => '€ change weighted by percentage';

  @override
  String get trendSortEuro => '€ change';

  @override
  String get trendSortPercent => '% change';

  @override
  String get trendPriceRange => 'Price range';

  @override
  String get trendPriceRangeHint =>
      'Only cards whose current price is in this range (also used on Home).';

  @override
  String get trendNoLimit => 'no limit';

  @override
  String get apply => 'Apply';

  @override
  String get arrangeSeats => 'Change seats';

  @override
  String get arrangeSeatsHint => 'Tap two players to swap their seats';

  @override
  String get deckInGame => 'Deck';

  @override
  String get deckArtFromCard => 'Art from a card';

  @override
  String get tableLayoutHint =>
      'This is how you\'ll sit around the phone. Tap two seats in the diagram to swap them; tap a player in the list to change it.';

  @override
  String get done => 'Done';

  @override
  String get newFolder => 'New folder';

  @override
  String get moveToFolder => 'Move to folder';

  @override
  String get copyToFolder => 'Copy to folder';

  @override
  String get duplicate => 'Duplicate';

  @override
  String deckCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get deckDuplicated => 'Deck duplicated';

  @override
  String deleteFolderConfirm(String name) {
    return 'Delete the folder “$name”? Its decks and subfolders move to the parent folder.';
  }

  @override
  String deleteDecksConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count decks?',
      one: 'Delete 1 deck?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersNote =>
      'Deleted folders leave their decks and subfolders to the parent folder.';

  @override
  String folderSummary(int decks, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      decks,
      locale: localeName,
      other: '$decks decks',
      one: '1 deck',
      zero: 'no decks',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: ' · $folders folders',
      one: ' · 1 folder',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get folderEmpty =>
      'Empty folder.\nCreate a deck here or move existing ones in.';

  @override
  String selectedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get filterTypesHint => 'One tap: required. Two taps: excluded.';

  @override
  String get typeMatchAll => 'All types';

  @override
  String get typeMatchAny => 'Any of them';

  @override
  String get textMatchAll => 'All (AND)';

  @override
  String get textMatchAny => 'Any (OR)';

  @override
  String get textRuleContains => 'Contains (tap to exclude)';

  @override
  String get textRuleExcludes => 'Doesn\'t contain (tap to include)';

  @override
  String get textRuleHint => 'e.g. draw \"a card\"';

  @override
  String get addTextRule => 'Condition';

  @override
  String get filterPower => 'Power';

  @override
  String get filterToughness => 'Toughness';

  @override
  String get filterSpecial => 'Special';

  @override
  String get layoutTitle => 'Layout';

  @override
  String get layoutRows => 'One per row';

  @override
  String layoutColumns(int count) {
    return '$count columns';
  }

  @override
  String get addFilterIdentity => 'Commander identity';

  @override
  String addFilterLegal(String format) {
    return 'Legal in $format';
  }

  @override
  String addingTo(String board) {
    return 'Adding to: $board';
  }

  @override
  String get guessTitle => 'Guess the card';

  @override
  String get homeGuess => 'Guess';

  @override
  String get guessInputHint => 'Type a card name…';

  @override
  String guessAttempts(int count, int max) {
    return 'Guess $count of $max';
  }

  @override
  String guessAttemptsUnlimited(int count) {
    return 'Guess $count';
  }

  @override
  String get guessAttrColors => 'Colors';

  @override
  String get guessAttrManaValue => 'Mana';

  @override
  String get guessAttrTypes => 'Type';

  @override
  String get guessAttrSubtypes => 'Subtypes';

  @override
  String get guessAttrRarity => 'Rarity';

  @override
  String get guessAttrYear => 'Year';

  @override
  String get guessAttrPT => 'P/T';

  @override
  String get guessAttrPopularity => 'EDHREC';

  @override
  String guessNextHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Next hint after $count misses',
      one: 'Next hint after 1 miss',
    );
    return '$_temp0';
  }

  @override
  String get guessHintManaCost => 'Mana cost';

  @override
  String get guessHintText => 'Text';

  @override
  String guessHintFirstLetter(String letter) {
    return 'Starts with “$letter”';
  }

  @override
  String guessWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Got it in $count guesses!',
      one: 'Got it on the first try!',
    );
    return '$_temp0';
  }

  @override
  String get guessLost => 'This was the card';

  @override
  String get guessNewGame => 'New game';

  @override
  String get guessGiveUp => 'Give up';

  @override
  String get guessGiveUpConfirm => 'Reveal the card? The game counts as lost.';

  @override
  String get guessOpenCard => 'Open card';

  @override
  String get guessEmptyPool =>
      'No cards match these settings.\nWiden the filters.';

  @override
  String get guessAlready => 'Already guessed';

  @override
  String get guessFirstGuess =>
      'Try any card: each guess tells you what it has in common with the hidden one.';

  @override
  String get guessSettingsTitle => 'Game settings';

  @override
  String get guessPoolSize => 'Most played cards (EDHREC ranking)';

  @override
  String get guessPoolAll => 'All';

  @override
  String guessPoolTop(int count) {
    return 'Top $count';
  }

  @override
  String get guessYears => 'Year of first printing';

  @override
  String guessYearsRange(int from, int to) {
    return 'from $from to $to';
  }

  @override
  String get guessFormat => 'Legal in';

  @override
  String get guessFormatAny => 'Any format';

  @override
  String get guessColors => 'Colors (at most these)';

  @override
  String get guessTypes => 'Types (at least one; none = all)';

  @override
  String get guessMaxAttempts => 'Guesses';

  @override
  String get guessUnlimited => 'Unlimited';

  @override
  String get guessHintEvery => 'Hints';

  @override
  String get guessHintEveryOff => 'Off';

  @override
  String guessHintEveryN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'One every $count misses',
      one: 'One every miss',
    );
    return '$_temp0';
  }

  @override
  String guessPoolCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count possible cards',
      one: '1 possible card',
      zero: 'No possible cards',
    );
    return '$_temp0';
  }

  @override
  String get guessSaveAndNew => 'Save and new game';

  @override
  String get guessSettingsNote => 'Changes apply from the next game.';

  @override
  String get guessStatsTitle => 'Statistics';

  @override
  String get guessStatsPlayed => 'Played';

  @override
  String get guessStatsWinRate => 'Won';

  @override
  String get guessStatsStreak => 'Streak';

  @override
  String get guessStatsBest => 'Best';

  @override
  String get guessStatsDistribution => 'Guesses per win';

  @override
  String get guessStatsLost => 'Lost';

  @override
  String get guessStatsReset => 'Reset statistics';

  @override
  String get guessHelpTitle => 'How to play';

  @override
  String get guessHelpIntro =>
      'Guess the hidden card. Type any card name: for each attribute you see how close it is to the hidden one.';

  @override
  String get guessHelpMatch => 'Same';

  @override
  String get guessHelpClose => 'Close: partly shared, or a small difference';

  @override
  String get guessHelpMiss => 'Different';

  @override
  String get guessHelpArrows =>
      'The hidden card has a higher (↑) or lower (↓) value. For EDHREC a lower number means more played.';

  @override
  String get guessHelpHints =>
      'After some misses hints unlock: blurred art (sharper each time), mana cost, text and first letter.';

  @override
  String get guessYearsAny => 'All years';

  @override
  String webAddCard(String name) {
    return 'Add $name';
  }

  @override
  String webInDeck(int count) {
    return '$count in deck';
  }
}
