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

  /// No description provided for @searchResultsCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna carta} =1{1 carta} other{{count} carte}}'**
  String searchResultsCount(int count);

  /// No description provided for @searchNoResults.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta trovata.\nProva a cambiare la ricerca o i filtri.'**
  String get searchNoResults;

  /// No description provided for @searchClearFilters.
  ///
  /// In it, this message translates to:
  /// **'Azzera filtri'**
  String get searchClearFilters;

  /// No description provided for @viewGrid.
  ///
  /// In it, this message translates to:
  /// **'Griglia'**
  String get viewGrid;

  /// No description provided for @viewList.
  ///
  /// In it, this message translates to:
  /// **'Lista'**
  String get viewList;

  /// No description provided for @sortTitle.
  ///
  /// In it, this message translates to:
  /// **'Ordina per'**
  String get sortTitle;

  /// No description provided for @sortRelevance.
  ///
  /// In it, this message translates to:
  /// **'Rilevanza'**
  String get sortRelevance;

  /// No description provided for @sortName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get sortName;

  /// No description provided for @sortCmc.
  ///
  /// In it, this message translates to:
  /// **'Valore di mana'**
  String get sortCmc;

  /// No description provided for @sortPriceAsc.
  ///
  /// In it, this message translates to:
  /// **'Prezzo crescente'**
  String get sortPriceAsc;

  /// No description provided for @sortPriceDesc.
  ///
  /// In it, this message translates to:
  /// **'Prezzo decrescente'**
  String get sortPriceDesc;

  /// No description provided for @filtersTitle.
  ///
  /// In it, this message translates to:
  /// **'Filtri'**
  String get filtersTitle;

  /// No description provided for @filtersReset.
  ///
  /// In it, this message translates to:
  /// **'Azzera'**
  String get filtersReset;

  /// No description provided for @filtersApply.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna carta} =1{Mostra 1 carta} other{Mostra {count} carte}}'**
  String filtersApply(int count);

  /// No description provided for @filterColors.
  ///
  /// In it, this message translates to:
  /// **'Colori'**
  String get filterColors;

  /// No description provided for @colorMatchExact.
  ///
  /// In it, this message translates to:
  /// **'Esatti'**
  String get colorMatchExact;

  /// No description provided for @colorMatchIncluding.
  ///
  /// In it, this message translates to:
  /// **'Inclusi'**
  String get colorMatchIncluding;

  /// No description provided for @colorMatchAtMost.
  ///
  /// In it, this message translates to:
  /// **'Al massimo'**
  String get colorMatchAtMost;

  /// No description provided for @filterColorless.
  ///
  /// In it, this message translates to:
  /// **'Incolore'**
  String get filterColorless;

  /// No description provided for @filterIdentity.
  ///
  /// In it, this message translates to:
  /// **'Identità di colore'**
  String get filterIdentity;

  /// No description provided for @filterIdentityHint.
  ///
  /// In it, this message translates to:
  /// **'Carte giocabili in un mazzo Commander con questi colori'**
  String get filterIdentityHint;

  /// No description provided for @filterTypes.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get filterTypes;

  /// No description provided for @typeCreature.
  ///
  /// In it, this message translates to:
  /// **'Creatura'**
  String get typeCreature;

  /// No description provided for @typeInstant.
  ///
  /// In it, this message translates to:
  /// **'Istantaneo'**
  String get typeInstant;

  /// No description provided for @typeSorcery.
  ///
  /// In it, this message translates to:
  /// **'Stregoneria'**
  String get typeSorcery;

  /// No description provided for @typeArtifact.
  ///
  /// In it, this message translates to:
  /// **'Artefatto'**
  String get typeArtifact;

  /// No description provided for @typeEnchantment.
  ///
  /// In it, this message translates to:
  /// **'Incantesimo'**
  String get typeEnchantment;

  /// No description provided for @typePlaneswalker.
  ///
  /// In it, this message translates to:
  /// **'Planeswalker'**
  String get typePlaneswalker;

  /// No description provided for @typeLand.
  ///
  /// In it, this message translates to:
  /// **'Terra'**
  String get typeLand;

  /// No description provided for @typeBattle.
  ///
  /// In it, this message translates to:
  /// **'Battaglia'**
  String get typeBattle;

  /// No description provided for @typeLegendary.
  ///
  /// In it, this message translates to:
  /// **'Leggendario'**
  String get typeLegendary;

  /// No description provided for @filterSubtype.
  ///
  /// In it, this message translates to:
  /// **'Sottotipo o parola nel tipo'**
  String get filterSubtype;

  /// No description provided for @filterSubtypeHint.
  ///
  /// In it, this message translates to:
  /// **'es. Goblin, Equipaggiamento'**
  String get filterSubtypeHint;

  /// No description provided for @filterCmc.
  ///
  /// In it, this message translates to:
  /// **'Valore di mana'**
  String get filterCmc;

  /// No description provided for @filterRarity.
  ///
  /// In it, this message translates to:
  /// **'Rarità'**
  String get filterRarity;

  /// No description provided for @rarityCommon.
  ///
  /// In it, this message translates to:
  /// **'Comune'**
  String get rarityCommon;

  /// No description provided for @rarityUncommon.
  ///
  /// In it, this message translates to:
  /// **'Non comune'**
  String get rarityUncommon;

  /// No description provided for @rarityRare.
  ///
  /// In it, this message translates to:
  /// **'Rara'**
  String get rarityRare;

  /// No description provided for @rarityMythic.
  ///
  /// In it, this message translates to:
  /// **'Mitica'**
  String get rarityMythic;

  /// No description provided for @raritySpecial.
  ///
  /// In it, this message translates to:
  /// **'Speciale'**
  String get raritySpecial;

  /// No description provided for @filterSet.
  ///
  /// In it, this message translates to:
  /// **'Espansione'**
  String get filterSet;

  /// No description provided for @filterAny.
  ///
  /// In it, this message translates to:
  /// **'Qualsiasi'**
  String get filterAny;

  /// No description provided for @filterSetSearch.
  ///
  /// In it, this message translates to:
  /// **'Cerca espansione…'**
  String get filterSetSearch;

  /// No description provided for @filterFormat.
  ///
  /// In it, this message translates to:
  /// **'Legale in'**
  String get filterFormat;

  /// No description provided for @filterOracleText.
  ///
  /// In it, this message translates to:
  /// **'Testo della carta'**
  String get filterOracleText;

  /// No description provided for @filterOracleTextHint.
  ///
  /// In it, this message translates to:
  /// **'es. pesca una carta'**
  String get filterOracleTextHint;

  /// No description provided for @filterPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo (stampa più economica)'**
  String get filterPrice;

  /// No description provided for @priceMin.
  ///
  /// In it, this message translates to:
  /// **'Min €'**
  String get priceMin;

  /// No description provided for @priceMax.
  ///
  /// In it, this message translates to:
  /// **'Max €'**
  String get priceMax;

  /// No description provided for @detailPrints.
  ///
  /// In it, this message translates to:
  /// **'Stampe ({count})'**
  String detailPrints(int count);

  /// No description provided for @detailPrices.
  ///
  /// In it, this message translates to:
  /// **'Prezzi Cardmarket'**
  String get detailPrices;

  /// No description provided for @priceNonFoil.
  ///
  /// In it, this message translates to:
  /// **'Normale'**
  String get priceNonFoil;

  /// No description provided for @priceFoil.
  ///
  /// In it, this message translates to:
  /// **'Foil'**
  String get priceFoil;

  /// No description provided for @detailLegality.
  ///
  /// In it, this message translates to:
  /// **'Legalità'**
  String get detailLegality;

  /// No description provided for @legalityLegal.
  ///
  /// In it, this message translates to:
  /// **'Legale'**
  String get legalityLegal;

  /// No description provided for @legalityNotLegal.
  ///
  /// In it, this message translates to:
  /// **'Non legale'**
  String get legalityNotLegal;

  /// No description provided for @legalityRestricted.
  ///
  /// In it, this message translates to:
  /// **'Ristretta'**
  String get legalityRestricted;

  /// No description provided for @detailOwned.
  ///
  /// In it, this message translates to:
  /// **'Nella tua collezione: {total}'**
  String detailOwned(int total);

  /// No description provided for @detailOwnedExact.
  ///
  /// In it, this message translates to:
  /// **'{exact} di questa stampa'**
  String detailOwnedExact(int exact);

  /// No description provided for @detailInWishlist.
  ///
  /// In it, this message translates to:
  /// **'In wishlist: {count}'**
  String detailInWishlist(int count);

  /// No description provided for @addCollection.
  ///
  /// In it, this message translates to:
  /// **'Collezione'**
  String get addCollection;

  /// No description provided for @addWishlist.
  ///
  /// In it, this message translates to:
  /// **'Wishlist'**
  String get addWishlist;

  /// No description provided for @addToDeck.
  ///
  /// In it, this message translates to:
  /// **'Mazzo'**
  String get addToDeck;

  /// No description provided for @addToDeckSoon.
  ///
  /// In it, this message translates to:
  /// **'Disponibile con il deckbuilder (Fase 3)'**
  String get addToDeckSoon;

  /// No description provided for @addedToCollection.
  ///
  /// In it, this message translates to:
  /// **'Aggiunta alla collezione'**
  String get addedToCollection;

  /// No description provided for @addedToWishlist.
  ///
  /// In it, this message translates to:
  /// **'Aggiunta alla wishlist'**
  String get addedToWishlist;

  /// No description provided for @flipCard.
  ///
  /// In it, this message translates to:
  /// **'Gira la carta'**
  String get flipCard;

  /// No description provided for @detailArtist.
  ///
  /// In it, this message translates to:
  /// **'Illustrata da {artist}'**
  String detailArtist(String artist);

  /// No description provided for @loyalty.
  ///
  /// In it, this message translates to:
  /// **'Fedeltà {value}'**
  String loyalty(String value);

  /// No description provided for @defense.
  ///
  /// In it, this message translates to:
  /// **'Difesa {value}'**
  String defense(String value);

  /// No description provided for @reservedList.
  ///
  /// In it, this message translates to:
  /// **'Reserved List'**
  String get reservedList;

  /// No description provided for @gameChanger.
  ///
  /// In it, this message translates to:
  /// **'Game Changer'**
  String get gameChanger;

  /// No description provided for @openLinkFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire il link'**
  String get openLinkFailed;

  /// No description provided for @addToEllipsis.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi a mazzo o lista…'**
  String get addToEllipsis;

  /// No description provided for @addToTitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi «{name}» a'**
  String addToTitle(String name);

  /// No description provided for @addedTo.
  ///
  /// In it, this message translates to:
  /// **'Aggiunta a {name}'**
  String addedTo(String name);

  /// No description provided for @sectionDecks.
  ///
  /// In it, this message translates to:
  /// **'Mazzi'**
  String get sectionDecks;

  /// No description provided for @sectionLists.
  ///
  /// In it, this message translates to:
  /// **'Liste'**
  String get sectionLists;

  /// No description provided for @newList.
  ///
  /// In it, this message translates to:
  /// **'Nuova lista'**
  String get newList;

  /// No description provided for @newDeck.
  ///
  /// In it, this message translates to:
  /// **'Nuovo mazzo'**
  String get newDeck;

  /// No description provided for @listName.
  ///
  /// In it, this message translates to:
  /// **'Nome della lista'**
  String get listName;

  /// No description provided for @deckName.
  ///
  /// In it, this message translates to:
  /// **'Nome del mazzo'**
  String get deckName;

  /// No description provided for @deckFormat.
  ///
  /// In it, this message translates to:
  /// **'Formato'**
  String get deckFormat;

  /// No description provided for @formatCasual.
  ///
  /// In it, this message translates to:
  /// **'Libero'**
  String get formatCasual;

  /// No description provided for @create.
  ///
  /// In it, this message translates to:
  /// **'Crea'**
  String get create;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @previewOpen.
  ///
  /// In it, this message translates to:
  /// **'Apri scheda'**
  String get previewOpen;

  /// No description provided for @rename.
  ///
  /// In it, this message translates to:
  /// **'Rinomina'**
  String get rename;

  /// No description provided for @delete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @deleteListConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare la lista «{name}» e tutte le sue carte?'**
  String deleteListConfirm(String name);

  /// No description provided for @collectionValue.
  ///
  /// In it, this message translates to:
  /// **'Valore della collezione'**
  String get collectionValue;

  /// No description provided for @cardsAndUnique.
  ///
  /// In it, this message translates to:
  /// **'{cards} carte · {unique} diverse'**
  String cardsAndUnique(int cards, int unique);

  /// No description provided for @cardsCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta} other{{count} carte}}'**
  String cardsCount(int count);

  /// No description provided for @cardsWord.
  ///
  /// In it, this message translates to:
  /// **'carte'**
  String get cardsWord;

  /// No description provided for @statistics.
  ///
  /// In it, this message translates to:
  /// **'Statistiche'**
  String get statistics;

  /// No description provided for @sortRecent.
  ///
  /// In it, this message translates to:
  /// **'Aggiunte di recente'**
  String get sortRecent;

  /// No description provided for @sortValue.
  ///
  /// In it, this message translates to:
  /// **'Valore'**
  String get sortValue;

  /// No description provided for @listEmpty.
  ///
  /// In it, this message translates to:
  /// **'Lista vuota.\nAggiungi carte dalla scheda di una carta in Cerca.'**
  String get listEmpty;

  /// No description provided for @filterInList.
  ///
  /// In it, this message translates to:
  /// **'Filtra per nome…'**
  String get filterInList;

  /// No description provided for @cardNotFound.
  ///
  /// In it, this message translates to:
  /// **'Carta non trovata'**
  String get cardNotFound;

  /// No description provided for @finish.
  ///
  /// In it, this message translates to:
  /// **'Finitura'**
  String get finish;

  /// No description provided for @finishEtched.
  ///
  /// In it, this message translates to:
  /// **'Etched'**
  String get finishEtched;

  /// No description provided for @condition.
  ///
  /// In it, this message translates to:
  /// **'Condizione'**
  String get condition;

  /// No description provided for @conditionNm.
  ///
  /// In it, this message translates to:
  /// **'Near Mint'**
  String get conditionNm;

  /// No description provided for @conditionEx.
  ///
  /// In it, this message translates to:
  /// **'Excellent'**
  String get conditionEx;

  /// No description provided for @conditionGd.
  ///
  /// In it, this message translates to:
  /// **'Good'**
  String get conditionGd;

  /// No description provided for @conditionLp.
  ///
  /// In it, this message translates to:
  /// **'Light Played'**
  String get conditionLp;

  /// No description provided for @conditionPl.
  ///
  /// In it, this message translates to:
  /// **'Played'**
  String get conditionPl;

  /// No description provided for @conditionPo.
  ///
  /// In it, this message translates to:
  /// **'Poor'**
  String get conditionPo;

  /// No description provided for @language.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get language;

  /// No description provided for @byRarity.
  ///
  /// In it, this message translates to:
  /// **'Per rarità'**
  String get byRarity;

  /// No description provided for @bySet.
  ///
  /// In it, this message translates to:
  /// **'Per espansione'**
  String get bySet;

  /// No description provided for @decksEmptyHint.
  ///
  /// In it, this message translates to:
  /// **'Nessun mazzo.\nCreane uno con il pulsante qui sotto.'**
  String get decksEmptyHint;

  /// No description provided for @deckEmptyHint.
  ///
  /// In it, this message translates to:
  /// **'Mazzo vuoto.\nAggiungi carte con il pulsante qui sotto o importa una lista dal menu.'**
  String get deckEmptyHint;

  /// No description provided for @deckCards.
  ///
  /// In it, this message translates to:
  /// **'Carte'**
  String get deckCards;

  /// No description provided for @groupBy.
  ///
  /// In it, this message translates to:
  /// **'Raggruppa per'**
  String get groupBy;

  /// No description provided for @groupType.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get groupType;

  /// No description provided for @groupCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get groupCategory;

  /// No description provided for @typeOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get typeOther;

  /// No description provided for @manaValueN.
  ///
  /// In it, this message translates to:
  /// **'Valore {value}'**
  String manaValueN(String value);

  /// No description provided for @colorWhite.
  ///
  /// In it, this message translates to:
  /// **'Bianco'**
  String get colorWhite;

  /// No description provided for @colorBlue.
  ///
  /// In it, this message translates to:
  /// **'Blu'**
  String get colorBlue;

  /// No description provided for @colorBlack.
  ///
  /// In it, this message translates to:
  /// **'Nero'**
  String get colorBlack;

  /// No description provided for @colorRed.
  ///
  /// In it, this message translates to:
  /// **'Rosso'**
  String get colorRed;

  /// No description provided for @colorGreen.
  ///
  /// In it, this message translates to:
  /// **'Verde'**
  String get colorGreen;

  /// No description provided for @colorMulticolor.
  ///
  /// In it, this message translates to:
  /// **'Multicolore'**
  String get colorMulticolor;

  /// No description provided for @noCategory.
  ///
  /// In it, this message translates to:
  /// **'Senza categoria'**
  String get noCategory;

  /// No description provided for @boardCommander.
  ///
  /// In it, this message translates to:
  /// **'Comandante'**
  String get boardCommander;

  /// No description provided for @boardMain.
  ///
  /// In it, this message translates to:
  /// **'Mazzo'**
  String get boardMain;

  /// No description provided for @boardSideboard.
  ///
  /// In it, this message translates to:
  /// **'Sideboard'**
  String get boardSideboard;

  /// No description provided for @boardMaybeboard.
  ///
  /// In it, this message translates to:
  /// **'Forse'**
  String get boardMaybeboard;

  /// No description provided for @ownedExact.
  ///
  /// In it, this message translates to:
  /// **'Possiedi questa stampa'**
  String get ownedExact;

  /// No description provided for @ownedOther.
  ///
  /// In it, this message translates to:
  /// **'Possiedi un\'altra edizione'**
  String get ownedOther;

  /// No description provided for @ownedMissing.
  ///
  /// In it, this message translates to:
  /// **'Mancanti'**
  String get ownedMissing;

  /// No description provided for @missingToComplete.
  ///
  /// In it, this message translates to:
  /// **'Mancano {count} carte · circa {cost} per completare'**
  String missingToComplete(int count, String cost);

  /// No description provided for @missingCopies.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 mancante} other{{count} mancanti}}'**
  String missingCopies(int count);

  /// No description provided for @deckIssuesCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 problema con le regole del formato} other{{count} problemi con le regole del formato}}'**
  String deckIssuesCount(int count);

  /// No description provided for @issueDeckSize.
  ///
  /// In it, this message translates to:
  /// **'Il mazzo ha {count} carte, ne servono {expected}'**
  String issueDeckSize(int count, int expected);

  /// No description provided for @issueSideboard.
  ///
  /// In it, this message translates to:
  /// **'La sideboard ha {count} carte (massimo {expected})'**
  String issueSideboard(int count, int expected);

  /// No description provided for @issueNoCommander.
  ///
  /// In it, this message translates to:
  /// **'Nessun comandante: spostane uno nella sezione Comandante'**
  String get issueNoCommander;

  /// No description provided for @issueTooManyCopies.
  ///
  /// In it, this message translates to:
  /// **'{name}: {count} copie (massimo {max})'**
  String issueTooManyCopies(String name, int count, int max);

  /// No description provided for @issueNotLegal.
  ///
  /// In it, this message translates to:
  /// **'{name} non è legale in questo formato'**
  String issueNotLegal(String name);

  /// No description provided for @issueOutsideIdentity.
  ///
  /// In it, this message translates to:
  /// **'{name} è fuori dall\'identità di colore del comandante'**
  String issueOutsideIdentity(String name);

  /// No description provided for @moveTo.
  ///
  /// In it, this message translates to:
  /// **'Sposta in {board}'**
  String moveTo(String board);

  /// No description provided for @setCategory.
  ///
  /// In it, this message translates to:
  /// **'Imposta categoria'**
  String get setCategory;

  /// No description provided for @setAsCover.
  ///
  /// In it, this message translates to:
  /// **'Usa come copertina'**
  String get setAsCover;

  /// No description provided for @setAsCommander.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi come comandante'**
  String get setAsCommander;

  /// No description provided for @removeFromDeck.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi dal mazzo'**
  String get removeFromDeck;

  /// No description provided for @addCards.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi carte'**
  String get addCards;

  /// No description provided for @onlyCommanderIdentity.
  ///
  /// In it, this message translates to:
  /// **'Solo carte nell\'identità del comandante'**
  String get onlyCommanderIdentity;

  /// No description provided for @onlyLegalIn.
  ///
  /// In it, this message translates to:
  /// **'Solo carte legali in {format}'**
  String onlyLegalIn(String format);

  /// No description provided for @importText.
  ///
  /// In it, this message translates to:
  /// **'Importa lista testuale'**
  String get importText;

  /// No description provided for @importTextHint.
  ///
  /// In it, this message translates to:
  /// **'1 Sol Ring (CMM) 410\n1 Command Tower\n…'**
  String get importTextHint;

  /// No description provided for @importAction.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get importAction;

  /// No description provided for @importDone.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta importata} other{{count} carte importate}}'**
  String importDone(int count);

  /// No description provided for @importNotFound.
  ///
  /// In it, this message translates to:
  /// **'Righe non riconosciute:'**
  String get importNotFound;

  /// No description provided for @exportText.
  ///
  /// In it, this message translates to:
  /// **'Copia come testo'**
  String get exportText;

  /// No description provided for @deckCopied.
  ///
  /// In it, this message translates to:
  /// **'Lista copiata negli appunti'**
  String get deckCopied;

  /// No description provided for @deleteDeckConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il mazzo «{name}»?'**
  String deleteDeckConfirm(String name);

  /// No description provided for @manaCurve.
  ///
  /// In it, this message translates to:
  /// **'Curva di mana'**
  String get manaCurve;

  /// No description provided for @averageManaValue.
  ///
  /// In it, this message translates to:
  /// **'Valore di mana medio: {value}'**
  String averageManaValue(String value);

  /// No description provided for @colorBalance.
  ///
  /// In it, this message translates to:
  /// **'Colori'**
  String get colorBalance;

  /// No description provided for @colorPips.
  ///
  /// In it, this message translates to:
  /// **'Simboli nei costi'**
  String get colorPips;

  /// No description provided for @colorSources.
  ///
  /// In it, this message translates to:
  /// **'Fonti (terre)'**
  String get colorSources;

  /// No description provided for @importCsv.
  ///
  /// In it, this message translates to:
  /// **'Importa CSV (Moxfield, ManaBox…)'**
  String get importCsv;

  /// No description provided for @exportCsv.
  ///
  /// In it, this message translates to:
  /// **'Esporta CSV'**
  String get exportCsv;

  /// No description provided for @settingsData.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati'**
  String get settingsData;

  /// No description provided for @backupExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta backup'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In it, this message translates to:
  /// **'Collezione, liste e mazzi in un file JSON da salvare o inviare'**
  String get backupExportHint;

  /// No description provided for @backupRestore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina backup'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In it, this message translates to:
  /// **'Sostituisce tutti i dati attuali con quelli di un backup'**
  String get backupRestoreHint;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In it, this message translates to:
  /// **'Tutte le liste e i mazzi attuali verranno sostituiti dal contenuto del backup. Continuare?'**
  String get backupRestoreConfirm;

  /// No description provided for @backupRestoreAction.
  ///
  /// In it, this message translates to:
  /// **'Ripristina'**
  String get backupRestoreAction;

  /// No description provided for @backupRestored.
  ///
  /// In it, this message translates to:
  /// **'Backup ripristinato: {lists} liste e {decks} mazzi'**
  String backupRestored(int lists, int decks);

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
