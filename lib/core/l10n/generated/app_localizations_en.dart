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
  String get searchComingSoon => 'Advanced search is coming in the next phase.';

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
