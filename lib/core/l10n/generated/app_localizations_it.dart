// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Mana Vault';

  @override
  String get navSearch => 'Cerca';

  @override
  String get navCollection => 'Collezione';

  @override
  String get navDecks => 'Mazzi';

  @override
  String get navLifetap => 'Partita';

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
  String get filterSubtypeHint => 'es. Goblin, Elfo (virgola = uno dei due)';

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
  String get filterOracleTextHint =>
      'Parole in qualsiasi ordine, \"tra virgolette\" per una frase esatta. Il pulsante a sinistra passa da contiene (+) a non contiene (−).';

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
  String get rename => 'Rinomina';

  @override
  String get delete => 'Elimina';

  @override
  String get save => 'Salva';

  @override
  String deleteListConfirm(String name) {
    return 'Eliminare la lista «$name» e tutte le sue carte?';
  }

  @override
  String get collectionValue => 'Valore della collezione';

  @override
  String cardsAndUnique(int cards, int unique) {
    final intl.NumberFormat cardsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String cardsString = cardsNumberFormat.format(cards);
    final intl.NumberFormat uniqueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String uniqueString = uniqueNumberFormat.format(unique);

    return '$cardsString carte · $uniqueString diverse';
  }

  @override
  String cardsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString carte',
      one: '1 carta',
    );
    return '$_temp0';
  }

  @override
  String get cardsWord => 'carte';

  @override
  String get statistics => 'Statistiche';

  @override
  String get sortRecent => 'Aggiunte di recente';

  @override
  String get sortValue => 'Valore';

  @override
  String get listEmpty =>
      'Lista vuota.\nAggiungi carte dalla scheda di una carta in Cerca.';

  @override
  String get filterInList => 'Filtra per nome…';

  @override
  String get cardNotFound => 'Carta non trovata';

  @override
  String get finish => 'Finitura';

  @override
  String get finishEtched => 'Etched';

  @override
  String get condition => 'Condizione';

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
  String get language => 'Lingua';

  @override
  String get byRarity => 'Per rarità';

  @override
  String get bySet => 'Per espansione';

  @override
  String get decksEmptyHint =>
      'Nessun mazzo.\nCreane uno con il pulsante qui sotto.';

  @override
  String get deckEmptyHint =>
      'Mazzo vuoto.\nAggiungi carte con il pulsante qui sotto o importa una lista dal menu.';

  @override
  String get deckCards => 'Carte';

  @override
  String get groupBy => 'Raggruppa per';

  @override
  String get groupType => 'Tipo';

  @override
  String get groupCategory => 'Tag';

  @override
  String get typeOther => 'Altro';

  @override
  String manaValueN(String value) {
    return 'Valore $value';
  }

  @override
  String get colorWhite => 'Bianco';

  @override
  String get colorBlue => 'Blu';

  @override
  String get colorBlack => 'Nero';

  @override
  String get colorRed => 'Rosso';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorMulticolor => 'Multicolore';

  @override
  String get noCategory => 'Senza tag';

  @override
  String get boardCommander => 'Comandante';

  @override
  String get boardMain => 'Mazzo';

  @override
  String get boardSideboard => 'Sideboard';

  @override
  String get boardMaybeboard => 'Forse';

  @override
  String get ownedExact => 'Possiedi questa stampa';

  @override
  String get ownedOther => 'Possiedi un\'altra edizione';

  @override
  String get ownedMissing => 'Mancanti';

  @override
  String missingToComplete(int count, String cost) {
    return 'Mancano $count carte · circa $cost per completare';
  }

  @override
  String missingCopies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mancanti',
      one: '1 mancante',
    );
    return '$_temp0';
  }

  @override
  String deckIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemi con le regole del formato',
      one: '1 problema con le regole del formato',
    );
    return '$_temp0';
  }

  @override
  String issueDeckSize(int count, int expected) {
    return 'Il mazzo ha $count carte, ne servono $expected';
  }

  @override
  String issueSideboard(int count, int expected) {
    return 'La sideboard ha $count carte (massimo $expected)';
  }

  @override
  String get issueNoCommander =>
      'Nessun comandante: spostane uno nella sezione Comandante';

  @override
  String issueTooManyCopies(String name, int count, int max) {
    return '$name: $count copie (massimo $max)';
  }

  @override
  String issueNotLegal(String name) {
    return '$name non è legale in questo formato';
  }

  @override
  String issueOutsideIdentity(String name) {
    return '$name è fuori dall\'identità di colore del comandante';
  }

  @override
  String moveTo(String board) {
    return 'Sposta in $board';
  }

  @override
  String get setAsCover => 'Usa come copertina';

  @override
  String get setAsCommander => 'Aggiungi come comandante';

  @override
  String get removeFromDeck => 'Rimuovi dal mazzo';

  @override
  String get addCards => 'Aggiungi carte';

  @override
  String get onlyCommanderIdentity =>
      'Solo carte nell\'identità del comandante';

  @override
  String onlyLegalIn(String format) {
    return 'Solo carte legali in $format';
  }

  @override
  String get importText => 'Importa lista testuale';

  @override
  String get importTextHint => '1 Sol Ring (CMM) 410\n1 Command Tower\n…';

  @override
  String get importAction => 'Importa';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte importate',
      one: '1 carta importata',
    );
    return '$_temp0';
  }

  @override
  String get importNotFound => 'Righe non riconosciute:';

  @override
  String get exportText => 'Copia come testo';

  @override
  String get deckCopied => 'Lista copiata negli appunti';

  @override
  String deleteDeckConfirm(String name) {
    return 'Eliminare il mazzo «$name»?';
  }

  @override
  String get manaCurve => 'Curva di mana';

  @override
  String averageManaValue(String value) {
    return 'Valore di mana medio: $value';
  }

  @override
  String get colorBalance => 'Colori';

  @override
  String get colorPips => 'Simboli nei costi';

  @override
  String get colorSources => 'Fonti (terre)';

  @override
  String get counterPoison => 'Veleno';

  @override
  String get counterCommanderTax => 'Tassa del comandante';

  @override
  String get counterEnergy => 'Energia';

  @override
  String get counterExperience => 'Esperienza';

  @override
  String get counterRad => 'Radiazioni';

  @override
  String get counterStorm => 'Tempesta';

  @override
  String get counters => 'Contatori';

  @override
  String get commanderDamage => 'Danni da comandante';

  @override
  String get commanderDamageHint =>
      'Traccia i danni ricevuti da ogni comandante (21 = sconfitta)';

  @override
  String commanderDamageFrom(String name) {
    return 'Da $name';
  }

  @override
  String get commanderDamageLethal => '21 o più: sconfitto';

  @override
  String get gameStatus => 'Stato della partita';

  @override
  String get monarch => 'Monarca';

  @override
  String get initiative => 'Iniziativa';

  @override
  String get lethal => 'Letale';

  @override
  String get rollDie => 'Tira un dado';

  @override
  String get flipCoin => 'Lancia una moneta';

  @override
  String get coinHeads => 'Testa';

  @override
  String get coinTails => 'Croce';

  @override
  String get firstPlayer => 'Chi inizia?';

  @override
  String get dayNightStart => 'Attiva giorno/notte';

  @override
  String get dayNightIsDay => 'È giorno · tocca per la notte';

  @override
  String get dayNightIsNight => 'È notte · tocca per il giorno';

  @override
  String get undo => 'Annulla ultima azione';

  @override
  String get restartGame => 'Ricomincia';

  @override
  String get restartGameConfirm =>
      'Riportare tutti ai punti vita iniziali e azzerare i contatori?';

  @override
  String get endGame => 'Termina partita';

  @override
  String get endGameConfirm => 'Terminare la partita in corso?';

  @override
  String playerN(int n) {
    return 'Giocatore $n';
  }

  @override
  String get startingLife => 'Punti vita iniziali';

  @override
  String get custom => 'Altro';

  @override
  String get gameInProgress => 'Partita in corso';

  @override
  String playersCount(int count) {
    return '$count giocatori';
  }

  @override
  String startedAt(String time) {
    return 'iniziata alle $time';
  }

  @override
  String get resumeGame => 'Riprendi partita';

  @override
  String get playersLabel => 'Giocatori';

  @override
  String get startGame => 'Inizia partita';

  @override
  String get newGame => 'Nuova partita';

  @override
  String get lifetapHelp =>
      'In partita: tocca la metà sinistra o destra di un giocatore per −1/+1, tieni premuto per ±5 ripetuto. Il pulsante «…» apre contatori, danni da comandante, monarca e iniziativa. Il pulsante centrale apre dadi, moneta, giorno/notte e annulla; tienilo premuto per uscire (la partita resta salvata).';

  @override
  String get trendWinners => 'Rialzi';

  @override
  String get trendLosers => 'Ribassi';

  @override
  String get trend24h => '24 ore';

  @override
  String get trend7d => '7 giorni';

  @override
  String get trend30d => '30 giorni';

  @override
  String get trendNoData =>
      'Lo storico dei prezzi si sta accumulando: i primi trend compariranno dopo un paio di aggiornamenti giornalieri del catalogo.';

  @override
  String get trendEmpty => 'Nessuna variazione con questi filtri.';

  @override
  String get moreTrendsHint =>
      'Le carte che salgono e scendono di più su Cardmarket';

  @override
  String get moreWebHubHint =>
      'EDHREC, Moxfield, Cardmarket e altri nel browser integrato';

  @override
  String get siteEdhrec => 'Statistiche e consigli per Commander';

  @override
  String get siteMoxfield => 'Deckbuilder e mazzi della community';

  @override
  String get siteArchidekt => 'Deckbuilder visuale';

  @override
  String get siteGoldfish => 'Metagame e prezzi';

  @override
  String get siteCardmarket => 'Compravendita carte in Europa';

  @override
  String get siteCardtrader => 'Marketplace di carte';

  @override
  String get siteScryfall => 'Ricerca carte avanzata';

  @override
  String get copyUrl => 'Copia link';

  @override
  String get urlCopied => 'Link copiato';

  @override
  String get openInBrowser => 'Apri nel browser';

  @override
  String get close => 'Chiudi';

  @override
  String get scanner => 'Scanner carte';

  @override
  String get scannerHint =>
      'Riconosci una carta con la fotocamera e aggiungila subito';

  @override
  String get scannerInstructions =>
      'Inquadra la carta nel riquadro. Per le carte recenti bastano il codice del set e il numero in basso a sinistra.';

  @override
  String cameraError(String error) {
    return 'Fotocamera non disponibile: $error';
  }

  @override
  String get scanAgain => 'Scansiona ancora';

  @override
  String get importCsv => 'Importa CSV (Moxfield, ManaBox…)';

  @override
  String get exportCsv => 'Esporta CSV';

  @override
  String get settingsData => 'I tuoi dati';

  @override
  String get backupExport => 'Esporta backup';

  @override
  String get backupExportHint =>
      'Collezione, liste, mazzi e giocatori (con foto e audio) in un file .zip da salvare o inviare';

  @override
  String get backupRestore => 'Ripristina backup';

  @override
  String get backupRestoreHint =>
      'Sostituisce tutti i dati attuali con quelli di un backup';

  @override
  String get backupRestoreConfirm =>
      'Tutte le liste e i mazzi attuali verranno sostituiti dal contenuto del backup. Continuare?';

  @override
  String get backupRestoreAction => 'Ripristina';

  @override
  String backupRestored(int lists, int decks) {
    return 'Backup ripristinato: $lists liste e $decks mazzi';
  }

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
      'Mana Vault è Fan Content non ufficiale, consentito dalla Fan Content Policy. Non approvato né sponsorizzato da Wizards of the Coast. Parti dei materiali utilizzati sono di proprietà di Wizards of the Coast. ©Wizards of the Coast LLC. Dati e immagini delle carte forniti da Scryfall.';

  @override
  String get aboutLicenses => 'Licenze open source';

  @override
  String get deckTags => 'Tag dei mazzi';

  @override
  String get deckTagsHint => 'Tag proposti per le carte di tutti i mazzi';

  @override
  String get settingsDecks => 'Mazzi';

  @override
  String get tagsTitle => 'Tag';

  @override
  String get newTag => 'Nuovo tag';

  @override
  String deleteTagConfirm(String name) {
    return 'Togliere «$name» dall\'elenco? Le carte che lo usano lo mantengono.';
  }

  @override
  String get deckTagsReorderHint => 'Tieni premuto e trascina per riordinare.';

  @override
  String get inDeck => 'Nel mazzo';

  @override
  String get inCollection => 'In collezione';

  @override
  String ownedSummary(int total, int exact) {
    return '$total · $exact di questa versione';
  }

  @override
  String get changePrinting => 'Cambia versione';

  @override
  String get openCardDetail => 'Scheda completa';

  @override
  String get viewAsGrid => 'Visualizza come griglia';

  @override
  String get viewAsList => 'Visualizza come lista';

  @override
  String get issueCardOutsideIdentity =>
      'Fuori dall\'identità di colore del comandante';

  @override
  String get issueCardNotLegal => 'Non legale in questo formato';

  @override
  String issueCardTooManyCopies(int count, int max) {
    return '$count copie nel mazzo, massimo $max';
  }

  @override
  String get ownedShortExact => 'possedute';

  @override
  String get ownedShortOther => 'altra stampa';

  @override
  String get ownedShortMissing => 'mancanti';

  @override
  String get ownershipLegend =>
      'Verde: hai questa stampa · Giallo: hai la carta ma in un\'altra edizione · Rosso: ti manca';

  @override
  String deckCardCount(int count, int expected) {
    return '$count / $expected carte';
  }

  @override
  String deckIssuesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemi',
      one: '1 problema',
    );
    return '$_temp0';
  }

  @override
  String trendNoDataSince(String date) {
    return 'Lo storico dei prezzi è iniziato il $date. Scryfall aggiorna i prezzi una volta al giorno: le prime variazioni compariranno dopo il prossimo aggiornamento.';
  }

  @override
  String trendShortHistory(String date) {
    return 'Storico prezzi dal $date: finché non copre l\'intervallo scelto, la variazione è calcolata da quel giorno.';
  }

  @override
  String get scannerNoText =>
      'Nessun testo letto: avvicina la carta e tienila ferma.';

  @override
  String get scannerNoCode =>
      'Testo letto, ma non trovo codice del set o nome.';

  @override
  String scannerReadNotFound(String text) {
    return 'Letto $text: nessuna carta corrispondente';
  }

  @override
  String scannerError(String error) {
    return 'Errore di lettura: $error';
  }

  @override
  String get players => 'Giocatori';

  @override
  String get playersHint =>
      'Profili con mazzi, immagini e frasi per il Lifetap';

  @override
  String get playersEmpty =>
      'Aggiungi i tuoi amici: foto, mazzi che giocano, immagini e frasi da usare in partita.';

  @override
  String get newPlayer => 'Nuovo giocatore';

  @override
  String get playerName => 'Nome del giocatore';

  @override
  String playerSummary(int decks, int images, int phrases) {
    return '$decks mazzi · $images immagini · $phrases frasi';
  }

  @override
  String deletePlayerConfirm(String name) {
    return 'Eliminare «$name» con mazzi, immagini e frasi?';
  }

  @override
  String get fromGallery => 'Dalla galleria';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get removePhoto => 'Rimuovi foto';

  @override
  String get playerDecks => 'Mazzi';

  @override
  String get playerImages => 'Immagini';

  @override
  String get playerPhrases => 'Frasi';

  @override
  String get playerDecksEmpty =>
      'Aggiungi i mazzi che gioca: in partita il box mostrerà la loro illustrazione.';

  @override
  String get playerImagesEmpty =>
      'Aggiungi immagini (facce, reazioni…) divise in positive, negative e neutre.';

  @override
  String get playerPhrasesEmpty =>
      'Aggiungi frasi da far dire alla voce del telefono o registrate con il microfono.';

  @override
  String get newPlayerDeck => 'Nuovo mazzo';

  @override
  String get addImages => 'Aggiungi immagini';

  @override
  String get newPhrase => 'Nuova frase';

  @override
  String get editPhrase => 'Modifica frase';

  @override
  String get deckNeverUsed => 'Mai usato in partita';

  @override
  String deckUsedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usato $count volte',
      one: 'Usato 1 volta',
    );
    return '$_temp0';
  }

  @override
  String get moments => 'Momenti';

  @override
  String get filterAll => 'Tutti';

  @override
  String get deleteImageConfirm =>
      'Eliminare l\'immagine? Le frasi abbinate restano, senza immagine.';

  @override
  String get deletePhraseConfirm => 'Eliminare la frase?';

  @override
  String deletePlayerDeckConfirm(String name) {
    return 'Eliminare il mazzo «$name» dal giocatore?';
  }

  @override
  String get audioPhrase => 'Audio';

  @override
  String get audioReady => 'Audio pronto';

  @override
  String get phraseVoice => 'Voce';

  @override
  String get phraseText => 'Cosa dice';

  @override
  String get phraseCaption => 'Didascalia (facoltativa)';

  @override
  String get record => 'Registra';

  @override
  String get stopRecording => 'Stop';

  @override
  String get importAudio => 'Carica file';

  @override
  String get listen => 'Ascolta';

  @override
  String get micPermissionDenied =>
      'Serve il permesso del microfono per registrare.';

  @override
  String get none => 'Nessuna';

  @override
  String get playerVoice => 'Voce';

  @override
  String get playerVoiceHint =>
      'Voce, tono e velocità con cui il telefono legge le sue frasi.';

  @override
  String get voicePitch => 'Tono';

  @override
  String get voiceRate => 'Velocità';

  @override
  String get voiceTestText => 'Frase di prova';

  @override
  String get voiceSample => 'Oddio che botta!';

  @override
  String get pickCardArt => 'Cerca carta';

  @override
  String get addPartner => 'Aggiungi partner';

  @override
  String get partner => 'Partner';

  @override
  String get fromMyDecks => 'Da un mio mazzo';

  @override
  String get noDecksYet => 'Non hai ancora creato mazzi.';

  @override
  String linkedToDeck(String name) {
    return 'Collegato a «$name»';
  }

  @override
  String get momentAny => 'Qualsiasi';

  @override
  String get momentGameStart => 'Inizio partita';

  @override
  String get momentTurnStart => 'Inizio turno';

  @override
  String get momentCommanderDealt => 'Fa danni da comandante';

  @override
  String get momentCommanderTaken => 'Subisce danni da comandante';

  @override
  String get momentNearDeath => 'Vicino alla morte';

  @override
  String get momentEliminated => 'Eliminato';

  @override
  String get momentEliminates => 'Elimina un avversario';

  @override
  String get momentMonarch => 'Monarca / iniziativa';

  @override
  String get momentVictory => 'Vittoria';

  @override
  String get whoPlays => 'Chi gioca';

  @override
  String get whoPlaysHint =>
      'Crea i profili dei giocatori per avere foto, mazzi e frasi in partita.';

  @override
  String get guestPlayer => 'Ospite';

  @override
  String get tapToChoosePlayer => 'Tocca per scegliere il giocatore';

  @override
  String get noDeck => 'Nessun mazzo';

  @override
  String get turnTracking => 'Segna i turni';

  @override
  String get turnTrackingHint =>
      'Evidenzia chi è di turno e attribuisce danni ed eliminazioni';

  @override
  String turnN(int n) {
    return 'Turno $n';
  }

  @override
  String get endTurn => 'Passa';

  @override
  String get startTurn => 'Inizio io';

  @override
  String get dealDamage => 'Infliggi';

  @override
  String commanderDamageTotal(int total, int lethal) {
    return 'Totale da questo comandante: $total / $lethal';
  }

  @override
  String get reactions => 'Reazioni';

  @override
  String get reactionsOn => 'Facce e frasi dei giocatori attive';

  @override
  String get reactionsMuted => 'In silenzio';

  @override
  String get settingsGame => 'Partita';

  @override
  String get reactionsHint =>
      'Durante la partita, a volte compare la faccia di un giocatore con una sua frase. Una sola reazione per volta.';

  @override
  String get reactionFrequency => 'Frequenza delle reazioni';

  @override
  String get frequencyOff => 'Spente';

  @override
  String get frequencyRare => 'Rare (1 su 5)';

  @override
  String get frequencyNormal => 'Normali (1 su 3)';

  @override
  String get frequencyOften => 'Frequenti (1 su 2)';

  @override
  String get frequencyAlways => 'Sempre';

  @override
  String get reactionSpecialAlways => 'Momenti speciali sempre';

  @override
  String get reactionSpecialAlwaysHint =>
      'Eliminazioni e vittoria hanno sempre una reazione';

  @override
  String get reactionCooldown => 'Pausa minima tra due reazioni';

  @override
  String secondsShort(int s) {
    return '$s s';
  }

  @override
  String get nearDeathThreshold => 'Soglia \"vicino alla morte\"';

  @override
  String get thresholdAuto => 'Automatica';

  @override
  String voiceNamed(String code) {
    return 'Voce $code';
  }

  @override
  String get voiceMale => 'maschile';

  @override
  String get voiceFemale => 'femminile';

  @override
  String get voiceOffline => 'offline';

  @override
  String get voiceOnline => 'serve internet';

  @override
  String get voicesUnavailable => 'Nessuna voce trovata per questa lingua.';

  @override
  String get voicesInstallHint =>
      'Altre voci: Impostazioni Android → Sintesi vocale → Servizi vocali di Google → Installa dati vocali → Italiano.';

  @override
  String get voiceUseDefault => 'Voce predefinita dell\'app';

  @override
  String get voicePhoneDefault => 'Voce del telefono';

  @override
  String get defaultVoice => 'Voce predefinita';

  @override
  String get defaultVoiceHint =>
      'Usata dai giocatori che non hanno scelto una voce';

  @override
  String get momentDamageDealt => 'Fa danni';

  @override
  String get momentDamageTaken => 'Subisce danni';

  @override
  String get momentLifeGained => 'Recupera vita';

  @override
  String get moodPositive => 'Positive';

  @override
  String get moodNegative => 'Negative';

  @override
  String get moodNeutral => 'Neutre';

  @override
  String get moodCategory => 'Categoria';

  @override
  String imageMoodTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Categoria delle $count immagini',
      one: 'Categoria dell\'immagine',
    );
    return '$_temp0';
  }

  @override
  String get phraseTargetAgainst => 'Contro chi';

  @override
  String get phraseTargetFrom => 'Da chi';

  @override
  String get phraseTargetAnyone => 'Chiunque';

  @override
  String get phraseTargetHint =>
      'Scegliendo un giocatore, la frase parte solo quando succede con lui, e più spesso delle altre.';

  @override
  String get reactionsInfo => 'Come funziona';

  @override
  String get infoImagesTitle => 'Immagini: tre categorie';

  @override
  String get infoImagesBody =>
      'Ogni immagine è positiva, negativa o neutra. Quando succede qualcosa in partita, compare un\'immagine a caso della categoria del momento; se non ce ne sono, la foto profilo.';

  @override
  String get infoPhrasesTitle => 'Frasi: legate ai momenti';

  @override
  String get infoPhrasesBody =>
      'Ogni frase ha uno o più momenti. «Qualsiasi» è il jolly, usato quando per un momento non c\'è niente di specifico.';

  @override
  String get infoTargetTitle => 'Contro chi / Da chi';

  @override
  String get infoTargetBody =>
      'Nei momenti con un altro giocatore (danni, eliminazioni) una frase può avere un bersaglio: parte solo con quel giocatore, e più spesso delle frasi generiche.';

  @override
  String get infoGameTitle => 'In partita';

  @override
  String get infoGameBody =>
      'Le variazioni di vita si valutano 2 secondi dopo l\'ultimo tocco. Ogni giocatore coinvolto può mostrare la sua faccia, ma parla uno solo. I danni normali sono attribuiti a chi è di turno: per questo conviene segnare i turni.';

  @override
  String get navHome => 'Home';

  @override
  String get seeAll => 'Vedi tutto';

  @override
  String get yourDecks => 'I tuoi mazzi';

  @override
  String get homeGameHint =>
      'Prepara il tavolo: giocatori, mazzi e punti vita.';

  @override
  String homeGameLast(int players, int life) {
    return 'Come l\'ultima volta: $players giocatori, $life punti vita';
  }

  @override
  String get homeGameSetup => 'Prepara';

  @override
  String get homeScanner => 'Scanner';

  @override
  String get homeTrends => 'Trend';

  @override
  String get homeMarket => 'Mercato oggi';

  @override
  String get paletteNotte => 'Notte';

  @override
  String get paletteIsola => 'Isola';

  @override
  String get palettePalude => 'Palude';

  @override
  String get paletteMontagna => 'Montagna';

  @override
  String get paletteForesta => 'Foresta';

  @override
  String get palettePianura => 'Pianura';

  @override
  String selectedCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionate',
      one: '1 selezionata',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String get moveSelection => 'Sposta';

  @override
  String removeSelectedConfirm(int count) {
    return 'Rimuovere $count carte dal mazzo?';
  }

  @override
  String get tagSelectionHint =>
      'Tocca un tag per aggiungerlo a tutte le carte selezionate, di nuovo per toglierlo.';

  @override
  String get trendSortRelevance => 'Rilevanza';

  @override
  String get trendSortRelevanceHint =>
      'Variazione in € pesata dalla percentuale';

  @override
  String get trendSortEuro => 'Variazione €';

  @override
  String get trendSortPercent => 'Variazione %';

  @override
  String get trendPriceRange => 'Fascia di prezzo';

  @override
  String get trendPriceRangeHint =>
      'Solo le carte con prezzo attuale in questa fascia (vale anche per la Home).';

  @override
  String get trendNoLimit => 'nessun limite';

  @override
  String get apply => 'Applica';

  @override
  String get arrangeSeats => 'Cambia posti';

  @override
  String get arrangeSeatsHint => 'Tocca due giocatori per scambiarli di posto';

  @override
  String get deckInGame => 'Mazzo';

  @override
  String get deckArtFromCard => 'Illustrazione di una carta';

  @override
  String get tableLayoutHint =>
      'Così siederete attorno al telefono. Tocca due posti nello schema per scambiarli; tocca un giocatore nell\'elenco per cambiarlo.';

  @override
  String get done => 'Fatto';

  @override
  String get newFolder => 'Nuova cartella';

  @override
  String get moveToFolder => 'Sposta in cartella';

  @override
  String get copyToFolder => 'Copia in cartella';

  @override
  String get duplicate => 'Duplica';

  @override
  String deckCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String get deckDuplicated => 'Mazzo duplicato';

  @override
  String deleteFolderConfirm(String name) {
    return 'Eliminare la cartella «$name»? I mazzi e le sottocartelle che contiene passano alla cartella superiore.';
  }

  @override
  String deleteDecksConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare $count mazzi?',
      one: 'Eliminare 1 mazzo?',
    );
    return '$_temp0';
  }

  @override
  String get deleteFoldersNote =>
      'Le cartelle eliminate lasciano mazzi e sottocartelle alla cartella superiore.';

  @override
  String folderSummary(int decks, int folders) {
    String _temp0 = intl.Intl.pluralLogic(
      decks,
      locale: localeName,
      other: '$decks mazzi',
      one: '1 mazzo',
      zero: 'nessun mazzo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: ' · $folders cartelle',
      one: ' · 1 cartella',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get folderEmpty =>
      'Cartella vuota.\nCrea un mazzo qui o spostaci quelli esistenti.';

  @override
  String selectedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '1 selezionato',
    );
    return '$_temp0';
  }

  @override
  String get filterTypesHint => 'Un tocco: richiesto. Due tocchi: escluso.';

  @override
  String get typeMatchAll => 'Tutti i tipi';

  @override
  String get typeMatchAny => 'Almeno uno';

  @override
  String get textMatchAll => 'Tutte (E)';

  @override
  String get textMatchAny => 'Almeno una (O)';

  @override
  String get textRuleContains => 'Contiene (tocca per escludere)';

  @override
  String get textRuleExcludes => 'Non contiene (tocca per includere)';

  @override
  String get textRuleHint => 'es. pesca \"una carta\"';

  @override
  String get addTextRule => 'Condizione';

  @override
  String get filterPower => 'Forza';

  @override
  String get filterToughness => 'Costituzione';

  @override
  String get filterSpecial => 'Speciali';

  @override
  String get layoutTitle => 'Disposizione';

  @override
  String get layoutRows => 'Una per riga';

  @override
  String layoutColumns(int count) {
    return '$count colonne';
  }

  @override
  String get addFilterIdentity => 'Identità del comandante';

  @override
  String addFilterLegal(String format) {
    return 'Legali in $format';
  }

  @override
  String addingTo(String board) {
    return 'Aggiungi in: $board';
  }

  @override
  String get guessTitle => 'Indovina la carta';

  @override
  String get homeGuess => 'Indovina';

  @override
  String get guessInputHint => 'Scrivi il nome di una carta…';

  @override
  String guessAttempts(int count, int max) {
    return 'Tentativo $count di $max';
  }

  @override
  String guessAttemptsUnlimited(int count) {
    return 'Tentativo $count';
  }

  @override
  String get guessAttrColors => 'Colori';

  @override
  String get guessAttrManaValue => 'Mana';

  @override
  String get guessAttrTypes => 'Tipo';

  @override
  String get guessAttrSubtypes => 'Sottotipi';

  @override
  String get guessAttrRarity => 'Rarità';

  @override
  String get guessAttrYear => 'Anno';

  @override
  String get guessAttrPT => 'F/C';

  @override
  String get guessAttrPopularity => 'EDHREC';

  @override
  String guessNextHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prossimo aiuto dopo $count errori',
      one: 'Prossimo aiuto dopo 1 errore',
    );
    return '$_temp0';
  }

  @override
  String get guessHintManaCost => 'Costo di mana';

  @override
  String get guessHintText => 'Testo';

  @override
  String guessHintFirstLetter(String letter) {
    return 'Inizia con «$letter»';
  }

  @override
  String guessWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Indovinata in $count tentativi!',
      one: 'Indovinata al primo colpo!',
    );
    return '$_temp0';
  }

  @override
  String get guessLost => 'Era questa la carta';

  @override
  String get guessNewGame => 'Nuova partita';

  @override
  String get guessGiveUp => 'Arrenditi';

  @override
  String get guessGiveUpConfirm =>
      'Vuoi vedere la carta? La partita conta come persa.';

  @override
  String get guessOpenCard => 'Apri scheda';

  @override
  String get guessEmptyPool =>
      'Nessuna carta con queste impostazioni.\nAllarga i filtri.';

  @override
  String get guessAlready => 'Già tentata';

  @override
  String get guessFirstGuess =>
      'Prova con una carta qualsiasi: ogni tentativo ti dice cosa ha in comune con quella nascosta.';

  @override
  String get guessSettingsTitle => 'Impostazioni del gioco';

  @override
  String get guessPoolSize => 'Carte più giocate (classifica EDHREC)';

  @override
  String get guessPoolAll => 'Tutte';

  @override
  String guessPoolTop(int count) {
    return 'Prime $count';
  }

  @override
  String get guessYears => 'Anno della prima stampa';

  @override
  String guessYearsRange(int from, int to) {
    return 'dal $from al $to';
  }

  @override
  String get guessFormat => 'Legali in';

  @override
  String get guessFormatAny => 'Qualsiasi formato';

  @override
  String get guessColors => 'Colori (al massimo questi)';

  @override
  String get guessTypes => 'Tipi (almeno uno; nessuno = tutti)';

  @override
  String get guessMaxAttempts => 'Tentativi';

  @override
  String get guessUnlimited => 'Illimitati';

  @override
  String get guessHintEvery => 'Aiuti';

  @override
  String get guessHintEveryOff => 'Disattivati';

  @override
  String guessHintEveryN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uno ogni $count errori',
      one: 'Uno a ogni errore',
    );
    return '$_temp0';
  }

  @override
  String guessPoolCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte possibili',
      one: '1 carta possibile',
      zero: 'Nessuna carta possibile',
    );
    return '$_temp0';
  }

  @override
  String get guessSaveAndNew => 'Salva e nuova partita';

  @override
  String get guessSettingsNote =>
      'Le modifiche valgono dalla prossima partita.';

  @override
  String get guessStatsTitle => 'Statistiche';

  @override
  String get guessStatsPlayed => 'Partite';

  @override
  String get guessStatsWinRate => 'Vinte';

  @override
  String get guessStatsStreak => 'Serie';

  @override
  String get guessStatsBest => 'Record';

  @override
  String get guessStatsDistribution => 'Tentativi per vittoria';

  @override
  String get guessStatsLost => 'Perse';

  @override
  String get guessStatsReset => 'Azzera statistiche';

  @override
  String get guessHelpTitle => 'Come si gioca';

  @override
  String get guessHelpIntro =>
      'Indovina la carta nascosta. Scrivi il nome di una carta qualsiasi: per ogni caratteristica vedi quanto si avvicina a quella nascosta.';

  @override
  String get guessHelpMatch => 'Uguale';

  @override
  String get guessHelpClose =>
      'Vicino: in parte in comune, o differenza piccola';

  @override
  String get guessHelpMiss => 'Diverso';

  @override
  String get guessHelpArrows =>
      'La carta nascosta ha un valore più alto (↑) o più basso (↓). Per EDHREC un numero più basso vuol dire più giocata.';

  @override
  String get guessHelpHints =>
      'Dopo alcuni errori si sbloccano gli aiuti: illustrazione sfocata (sempre più nitida), costo di mana, testo e iniziale.';

  @override
  String get guessYearsAny => 'Tutti gli anni';

  @override
  String webAddCard(String name) {
    return 'Aggiungi $name';
  }

  @override
  String webInDeck(int count) {
    return '$count nel mazzo';
  }
}
