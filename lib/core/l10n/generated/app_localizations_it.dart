// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'MTG Companion';

  @override
  String get navSearch => 'Cerca';

  @override
  String get navCollection => 'Collezione';

  @override
  String get navDecks => 'Mazzi';

  @override
  String get navLifetap => 'Partita';

  @override
  String get navMore => 'Altro';

  @override
  String get onboardingTitle => 'Benvenuto';

  @override
  String get onboardingSubtitle =>
      'Per funzionare offline, l\'app scarica una volta il catalogo completo delle carte con prezzi e traduzioni. In seguito si aggiornerà da sola.';

  @override
  String get onboardingChecking => 'Controllo la versione più recente…';

  @override
  String onboardingDownloading(String received, String total) {
    return 'Download catalogo: $received di $total';
  }

  @override
  String get onboardingInstalling => 'Installazione e verifica…';

  @override
  String get onboardingFailed =>
      'Download non riuscito. Controlla la connessione e riprova.';

  @override
  String get onboardingRetry => 'Riprova';

  @override
  String get onboardingStart => 'Scarica catalogo';

  @override
  String get appUpdateRequired =>
      'Il catalogo disponibile richiede una versione più recente dell\'app.';

  @override
  String get searchHint => 'Cerca una carta…';

  @override
  String get searchComingSoon =>
      'La ricerca avanzata arriverà nella prossima fase.';

  @override
  String catalogSummary(int cards, int printings) {
    final intl.NumberFormat cardsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String cardsString = cardsNumberFormat.format(cards);
    final intl.NumberFormat printingsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String printingsString = printingsNumberFormat.format(printings);

    return '$cardsString carte · $printingsString stampe';
  }

  @override
  String get listCollection => 'Collezione';

  @override
  String get listWishlist => 'Wishlist';

  @override
  String get listTrade => 'Scambi';

  @override
  String get collectionComingSoon =>
      'La gestione di collezione e liste arriverà nella Fase 3.';

  @override
  String get decksEmpty =>
      'Nessun mazzo ancora. Il deckbuilder arriverà nella Fase 3.';

  @override
  String get lifetapComingSoon =>
      'Il segnapunti per 2-6 giocatori arriverà nella Fase 4.';

  @override
  String get moreTrends => 'Trend prezzi';

  @override
  String get moreWebHub => 'Siti MTG';

  @override
  String get moreSettings => 'Impostazioni';

  @override
  String get comingSoon => 'In arrivo';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsUiLanguage => 'Interfaccia';

  @override
  String get settingsCardLanguage => 'Dati carte';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsCatalog => 'Catalogo carte';

  @override
  String get catalogVersion => 'Versione';

  @override
  String get catalogDataDate => 'Dati Scryfall del';

  @override
  String get catalogContents => 'Contenuto';

  @override
  String get catalogCheckUpdates => 'Controlla aggiornamenti';

  @override
  String get catalogUpToDate => 'Il catalogo è aggiornato.';

  @override
  String get catalogUpdated => 'Catalogo aggiornato.';

  @override
  String get catalogChecking => 'Controllo in corso…';

  @override
  String catalogDownloading(int percent) {
    return 'Download $percent%';
  }

  @override
  String get catalogInstalling => 'Installazione…';

  @override
  String catalogError(String error) {
    return 'Errore: $error';
  }

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get aboutDisclaimer =>
      'MTG Companion è Fan Content non ufficiale, consentito dalla Fan Content Policy. Non approvato né sponsorizzato da Wizards of the Coast. Parti dei materiali utilizzati sono di proprietà di Wizards of the Coast. ©Wizards of the Coast LLC. Dati e immagini delle carte forniti da Scryfall.';

  @override
  String get aboutLicenses => 'Licenze open source';
}
