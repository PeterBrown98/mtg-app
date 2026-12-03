import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'MTG Companion'**
  String get appTitle;

  /// No description provided for @navSearch.
  ///
  /// In it, this message translates to:
  /// **'Cerca'**
  String get navSearch;

  /// No description provided for @navCollection.
  ///
  /// In it, this message translates to:
  /// **'Collezione'**
  String get navCollection;

  /// No description provided for @navDecks.
  ///
  /// In it, this message translates to:
  /// **'Mazzi'**
  String get navDecks;

  /// No description provided for @navLifetap.
  ///
  /// In it, this message translates to:
  /// **'Partita'**
  String get navLifetap;

  /// No description provided for @navMore.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get navMore;

  /// No description provided for @onboardingTitle.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Per funzionare offline, l\'app scarica una volta il catalogo completo delle carte con prezzi e traduzioni. In seguito si aggiornerà da sola.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingChecking.
  ///
  /// In it, this message translates to:
  /// **'Controllo la versione più recente…'**
  String get onboardingChecking;

  /// No description provided for @onboardingDownloading.
  ///
  /// In it, this message translates to:
  /// **'Download catalogo: {received} di {total}'**
  String onboardingDownloading(String received, String total);

  /// No description provided for @onboardingInstalling.
  ///
  /// In it, this message translates to:
  /// **'Installazione e verifica…'**
  String get onboardingInstalling;

  /// No description provided for @onboardingFailed.
  ///
  /// In it, this message translates to:
  /// **'Download non riuscito. Controlla la connessione e riprova.'**
  String get onboardingFailed;

  /// No description provided for @onboardingRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get onboardingRetry;

  /// No description provided for @onboardingStart.
  ///
  /// In it, this message translates to:
  /// **'Scarica catalogo'**
  String get onboardingStart;

  /// No description provided for @appUpdateRequired.
  ///
  /// In it, this message translates to:
  /// **'Il catalogo disponibile richiede una versione più recente dell\'app.'**
  String get appUpdateRequired;

  /// No description provided for @searchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca una carta…'**
  String get searchHint;

  /// No description provided for @searchComingSoon.
  ///
  /// In it, this message translates to:
  /// **'La ricerca avanzata arriverà nella prossima fase.'**
  String get searchComingSoon;

  /// No description provided for @catalogSummary.
  ///
  /// In it, this message translates to:
  /// **'{cards} carte · {printings} stampe'**
  String catalogSummary(int cards, int printings);

  /// No description provided for @listCollection.
  ///
  /// In it, this message translates to:
  /// **'Collezione'**
  String get listCollection;

  /// No description provided for @listWishlist.
  ///
  /// In it, this message translates to:
  /// **'Wishlist'**
  String get listWishlist;

  /// No description provided for @listTrade.
  ///
  /// In it, this message translates to:
  /// **'Scambi'**
  String get listTrade;

  /// No description provided for @collectionComingSoon.
  ///
  /// In it, this message translates to:
  /// **'La gestione di collezione e liste arriverà nella Fase 3.'**
  String get collectionComingSoon;

  /// No description provided for @decksEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun mazzo ancora. Il deckbuilder arriverà nella Fase 3.'**
  String get decksEmpty;

  /// No description provided for @lifetapComingSoon.
  ///
  /// In it, this message translates to:
  /// **'Il segnapunti per 2-6 giocatori arriverà nella Fase 4.'**
  String get lifetapComingSoon;

  /// No description provided for @moreTrends.
  ///
  /// In it, this message translates to:
  /// **'Trend prezzi'**
  String get moreTrends;

  /// No description provided for @moreWebHub.
  ///
  /// In it, this message translates to:
  /// **'Siti MTG'**
  String get moreWebHub;

  /// No description provided for @moreSettings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get moreSettings;

  /// No description provided for @comingSoon.
  ///
  /// In it, this message translates to:
  /// **'In arrivo'**
  String get comingSoon;

  /// No description provided for @settingsAppearance.
  ///
  /// In it, this message translates to:
  /// **'Aspetto'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In it, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeDark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @settingsLanguage.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get settingsLanguage;

  /// No description provided for @settingsUiLanguage.
  ///
  /// In it, this message translates to:
  /// **'Interfaccia'**
  String get settingsUiLanguage;

  /// No description provided for @settingsCardLanguage.
  ///
  /// In it, this message translates to:
  /// **'Dati carte'**
  String get settingsCardLanguage;

  /// No description provided for @languageItalian.
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// No description provided for @languageEnglish.
  ///
  /// In it, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsCatalog.
  ///
  /// In it, this message translates to:
  /// **'Catalogo carte'**
  String get settingsCatalog;

  /// No description provided for @catalogVersion.
  ///
  /// In it, this message translates to:
  /// **'Versione'**
  String get catalogVersion;

  /// No description provided for @catalogDataDate.
  ///
  /// In it, this message translates to:
  /// **'Dati Scryfall del'**
  String get catalogDataDate;

  /// No description provided for @catalogContents.
  ///
  /// In it, this message translates to:
  /// **'Contenuto'**
  String get catalogContents;

  /// No description provided for @catalogCheckUpdates.
  ///
  /// In it, this message translates to:
  /// **'Controlla aggiornamenti'**
  String get catalogCheckUpdates;

  /// No description provided for @catalogUpToDate.
  ///
  /// In it, this message translates to:
  /// **'Il catalogo è aggiornato.'**
  String get catalogUpToDate;

  /// No description provided for @catalogUpdated.
  ///
  /// In it, this message translates to:
  /// **'Catalogo aggiornato.'**
  String get catalogUpdated;

  /// No description provided for @catalogChecking.
  ///
  /// In it, this message translates to:
  /// **'Controllo in corso…'**
  String get catalogChecking;

  /// No description provided for @catalogDownloading.
  ///
  /// In it, this message translates to:
  /// **'Download {percent}%'**
  String catalogDownloading(int percent);

  /// No description provided for @catalogInstalling.
  ///
  /// In it, this message translates to:
  /// **'Installazione…'**
  String get catalogInstalling;

  /// No description provided for @catalogError.
  ///
  /// In it, this message translates to:
  /// **'Errore: {error}'**
  String catalogError(String error);

  /// No description provided for @settingsAbout.
  ///
  /// In it, this message translates to:
  /// **'Informazioni'**
  String get settingsAbout;

  /// No description provided for @aboutDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'MTG Companion è Fan Content non ufficiale, consentito dalla Fan Content Policy. Non approvato né sponsorizzato da Wizards of the Coast. Parti dei materiali utilizzati sono di proprietà di Wizards of the Coast. ©Wizards of the Coast LLC. Dati e immagini delle carte forniti da Scryfall.'**
  String get aboutDisclaimer;

  /// No description provided for @aboutLicenses.
  ///
  /// In it, this message translates to:
  /// **'Licenze open source'**
  String get aboutLicenses;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
