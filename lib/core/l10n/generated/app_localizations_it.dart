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
  String searchResultsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString carte',
      one: '1 carta',
      zero: 'Nessuna carta',
    );
    return '$_temp0';
  }

  @override
  String get searchNoResults =>
      'Nessuna carta trovata.\nProva a cambiare la ricerca o i filtri.';

  @override
  String get searchClearFilters => 'Azzera filtri';

  @override
  String get viewGrid => 'Griglia';

  @override
  String get viewList => 'Lista';

  @override
  String get sortTitle => 'Ordina per';

  @override
  String get sortRelevance => 'Rilevanza';

  @override
  String get sortName => 'Nome';

  @override
  String get sortCmc => 'Valore di mana';

  @override
  String get sortPriceAsc => 'Prezzo crescente';

  @override
  String get sortPriceDesc => 'Prezzo decrescente';

  @override
  String get filtersTitle => 'Filtri';

  @override
  String get filtersReset => 'Azzera';

  @override
  String filtersApply(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra $countString carte',
      one: 'Mostra 1 carta',
      zero: 'Nessuna carta',
    );
    return '$_temp0';
  }

  @override
  String get filterColors => 'Colori';

  @override
  String get colorMatchExact => 'Esatti';

  @override
  String get colorMatchIncluding => 'Inclusi';

  @override
  String get colorMatchAtMost => 'Al massimo';

  @override
  String get filterColorless => 'Incolore';

  @override
  String get filterIdentity => 'Identità di colore';

  @override
  String get filterIdentityHint =>
      'Carte giocabili in un mazzo Commander con questi colori';

  @override
  String get filterTypes => 'Tipo';

  @override
  String get typeCreature => 'Creatura';

  @override
  String get typeInstant => 'Istantaneo';

  @override
  String get typeSorcery => 'Stregoneria';

  @override
  String get typeArtifact => 'Artefatto';

  @override
  String get typeEnchantment => 'Incantesimo';

  @override
  String get typePlaneswalker => 'Planeswalker';

  @override
  String get typeLand => 'Terra';

  @override
  String get typeBattle => 'Battaglia';

  @override
  String get typeLegendary => 'Leggendario';

  @override
  String get filterSubtype => 'Sottotipo o parola nel tipo';

  @override
  String get filterSubtypeHint => 'es. Goblin, Equipaggiamento';

  @override
  String get filterCmc => 'Valore di mana';

  @override
  String get filterRarity => 'Rarità';

  @override
  String get rarityCommon => 'Comune';

  @override
  String get rarityUncommon => 'Non comune';

  @override
  String get rarityRare => 'Rara';

  @override
  String get rarityMythic => 'Mitica';

  @override
  String get raritySpecial => 'Speciale';

  @override
  String get filterSet => 'Espansione';

  @override
  String get filterAny => 'Qualsiasi';

  @override
  String get filterSetSearch => 'Cerca espansione…';

  @override
  String get filterFormat => 'Legale in';

  @override
  String get filterOracleText => 'Testo della carta';

  @override
  String get filterOracleTextHint => 'es. pesca una carta';

  @override
  String get filterPrice => 'Prezzo (stampa più economica)';

  @override
  String get priceMin => 'Min €';

  @override
  String get priceMax => 'Max €';

  @override
  String detailPrints(int count) {
    return 'Stampe ($count)';
  }

  @override
  String get detailPrices => 'Prezzi Cardmarket';

  @override
  String get priceNonFoil => 'Normale';

  @override
  String get priceFoil => 'Foil';

  @override
  String get detailLegality => 'Legalità';

  @override
  String get legalityLegal => 'Legale';

  @override
  String get legalityNotLegal => 'Non legale';

  @override
  String get legalityRestricted => 'Ristretta';

  @override
  String detailOwned(int total) {
    return 'Nella tua collezione: $total';
  }

  @override
  String detailOwnedExact(int exact) {
    return '$exact di questa stampa';
  }

  @override
  String detailInWishlist(int count) {
    return 'In wishlist: $count';
  }

  @override
  String get addCollection => 'Collezione';

  @override
  String get addWishlist => 'Wishlist';

  @override
  String get addToDeck => 'Mazzo';

  @override
  String get addToDeckSoon => 'Disponibile con il deckbuilder (Fase 3)';

  @override
  String get addedToCollection => 'Aggiunta alla collezione';

  @override
  String get addedToWishlist => 'Aggiunta alla wishlist';

  @override
  String get flipCard => 'Gira la carta';

  @override
  String detailArtist(String artist) {
    return 'Illustrata da $artist';
  }

  @override
  String loyalty(String value) {
    return 'Fedeltà $value';
  }

  @override
  String defense(String value) {
    return 'Difesa $value';
  }

  @override
  String get reservedList => 'Reserved List';

  @override
  String get gameChanger => 'Game Changer';

  @override
  String get openLinkFailed => 'Impossibile aprire il link';

  @override
  String get addToEllipsis => 'Aggiungi a mazzo o lista…';

  @override
  String addToTitle(String name) {
    return 'Aggiungi «$name» a';
  }

  @override
  String addedTo(String name) {
    return 'Aggiunta a $name';
  }

  @override
  String get sectionDecks => 'Mazzi';

  @override
  String get sectionLists => 'Liste';

  @override
  String get newList => 'Nuova lista';

  @override
  String get newDeck => 'Nuovo mazzo';

  @override
  String get listName => 'Nome della lista';

  @override
  String get deckName => 'Nome del mazzo';

  @override
  String get deckFormat => 'Formato';

  @override
  String get formatCasual => 'Libero';

  @override
  String get create => 'Crea';

  @override
  String get cancel => 'Annulla';

  @override
  String get previewOpen => 'Apri scheda';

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
