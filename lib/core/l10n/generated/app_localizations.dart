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
  /// **'Mana Vault'**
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
  /// **'es. Goblin, Elfo (virgola = uno dei due)'**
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
  /// **'Parole in qualsiasi ordine, \"tra virgolette\" per una frase esatta. Il pulsante a sinistra passa da contiene (+) a non contiene (−).'**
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
  /// **'Tag'**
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
  /// **'Senza tag'**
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

  /// No description provided for @counterPoison.
  ///
  /// In it, this message translates to:
  /// **'Veleno'**
  String get counterPoison;

  /// No description provided for @counterCommanderTax.
  ///
  /// In it, this message translates to:
  /// **'Tassa del comandante'**
  String get counterCommanderTax;

  /// No description provided for @counterEnergy.
  ///
  /// In it, this message translates to:
  /// **'Energia'**
  String get counterEnergy;

  /// No description provided for @counterExperience.
  ///
  /// In it, this message translates to:
  /// **'Esperienza'**
  String get counterExperience;

  /// No description provided for @counterRad.
  ///
  /// In it, this message translates to:
  /// **'Radiazioni'**
  String get counterRad;

  /// No description provided for @counterStorm.
  ///
  /// In it, this message translates to:
  /// **'Tempesta'**
  String get counterStorm;

  /// No description provided for @counters.
  ///
  /// In it, this message translates to:
  /// **'Contatori'**
  String get counters;

  /// No description provided for @commanderDamage.
  ///
  /// In it, this message translates to:
  /// **'Danni da comandante'**
  String get commanderDamage;

  /// No description provided for @commanderDamageHint.
  ///
  /// In it, this message translates to:
  /// **'Traccia i danni ricevuti da ogni comandante (21 = sconfitta)'**
  String get commanderDamageHint;

  /// No description provided for @commanderDamageFrom.
  ///
  /// In it, this message translates to:
  /// **'Da {name}'**
  String commanderDamageFrom(String name);

  /// No description provided for @commanderDamageLethal.
  ///
  /// In it, this message translates to:
  /// **'21 o più: sconfitto'**
  String get commanderDamageLethal;

  /// No description provided for @gameStatus.
  ///
  /// In it, this message translates to:
  /// **'Stato della partita'**
  String get gameStatus;

  /// No description provided for @monarch.
  ///
  /// In it, this message translates to:
  /// **'Monarca'**
  String get monarch;

  /// No description provided for @initiative.
  ///
  /// In it, this message translates to:
  /// **'Iniziativa'**
  String get initiative;

  /// No description provided for @lethal.
  ///
  /// In it, this message translates to:
  /// **'Letale'**
  String get lethal;

  /// No description provided for @rollDie.
  ///
  /// In it, this message translates to:
  /// **'Tira un dado'**
  String get rollDie;

  /// No description provided for @flipCoin.
  ///
  /// In it, this message translates to:
  /// **'Lancia una moneta'**
  String get flipCoin;

  /// No description provided for @coinHeads.
  ///
  /// In it, this message translates to:
  /// **'Testa'**
  String get coinHeads;

  /// No description provided for @coinTails.
  ///
  /// In it, this message translates to:
  /// **'Croce'**
  String get coinTails;

  /// No description provided for @firstPlayer.
  ///
  /// In it, this message translates to:
  /// **'Chi inizia?'**
  String get firstPlayer;

  /// No description provided for @dayNightStart.
  ///
  /// In it, this message translates to:
  /// **'Attiva giorno/notte'**
  String get dayNightStart;

  /// No description provided for @dayNightIsDay.
  ///
  /// In it, this message translates to:
  /// **'È giorno · tocca per la notte'**
  String get dayNightIsDay;

  /// No description provided for @dayNightIsNight.
  ///
  /// In it, this message translates to:
  /// **'È notte · tocca per il giorno'**
  String get dayNightIsNight;

  /// No description provided for @undo.
  ///
  /// In it, this message translates to:
  /// **'Annulla ultima azione'**
  String get undo;

  /// No description provided for @restartGame.
  ///
  /// In it, this message translates to:
  /// **'Ricomincia'**
  String get restartGame;

  /// No description provided for @restartGameConfirm.
  ///
  /// In it, this message translates to:
  /// **'Riportare tutti ai punti vita iniziali e azzerare i contatori?'**
  String get restartGameConfirm;

  /// No description provided for @endGame.
  ///
  /// In it, this message translates to:
  /// **'Termina partita'**
  String get endGame;

  /// No description provided for @endGameConfirm.
  ///
  /// In it, this message translates to:
  /// **'Terminare la partita in corso?'**
  String get endGameConfirm;

  /// No description provided for @playerN.
  ///
  /// In it, this message translates to:
  /// **'Giocatore {n}'**
  String playerN(int n);

  /// No description provided for @startingLife.
  ///
  /// In it, this message translates to:
  /// **'Punti vita iniziali'**
  String get startingLife;

  /// No description provided for @custom.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get custom;

  /// No description provided for @gameInProgress.
  ///
  /// In it, this message translates to:
  /// **'Partita in corso'**
  String get gameInProgress;

  /// No description provided for @playersCount.
  ///
  /// In it, this message translates to:
  /// **'{count} giocatori'**
  String playersCount(int count);

  /// No description provided for @startedAt.
  ///
  /// In it, this message translates to:
  /// **'iniziata alle {time}'**
  String startedAt(String time);

  /// No description provided for @resumeGame.
  ///
  /// In it, this message translates to:
  /// **'Riprendi partita'**
  String get resumeGame;

  /// No description provided for @playersLabel.
  ///
  /// In it, this message translates to:
  /// **'Giocatori'**
  String get playersLabel;

  /// No description provided for @startGame.
  ///
  /// In it, this message translates to:
  /// **'Inizia partita'**
  String get startGame;

  /// No description provided for @newGame.
  ///
  /// In it, this message translates to:
  /// **'Nuova partita'**
  String get newGame;

  /// No description provided for @lifetapHelp.
  ///
  /// In it, this message translates to:
  /// **'In partita: tocca la metà sinistra o destra di un giocatore per −1/+1, tieni premuto per ±5 ripetuto. Il pulsante «…» apre contatori, danni da comandante, monarca e iniziativa. Il pulsante centrale apre dadi, moneta, giorno/notte e annulla; tienilo premuto per uscire (la partita resta salvata).'**
  String get lifetapHelp;

  /// No description provided for @trendWinners.
  ///
  /// In it, this message translates to:
  /// **'Rialzi'**
  String get trendWinners;

  /// No description provided for @trendLosers.
  ///
  /// In it, this message translates to:
  /// **'Ribassi'**
  String get trendLosers;

  /// No description provided for @trend24h.
  ///
  /// In it, this message translates to:
  /// **'24 ore'**
  String get trend24h;

  /// No description provided for @trend7d.
  ///
  /// In it, this message translates to:
  /// **'7 giorni'**
  String get trend7d;

  /// No description provided for @trend30d.
  ///
  /// In it, this message translates to:
  /// **'30 giorni'**
  String get trend30d;

  /// No description provided for @trendNoData.
  ///
  /// In it, this message translates to:
  /// **'Lo storico dei prezzi si sta accumulando: i primi trend compariranno dopo un paio di aggiornamenti giornalieri del catalogo.'**
  String get trendNoData;

  /// No description provided for @trendEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna variazione con questi filtri.'**
  String get trendEmpty;

  /// No description provided for @moreTrendsHint.
  ///
  /// In it, this message translates to:
  /// **'Le carte che salgono e scendono di più su Cardmarket'**
  String get moreTrendsHint;

  /// No description provided for @moreWebHubHint.
  ///
  /// In it, this message translates to:
  /// **'EDHREC, Moxfield, Cardmarket e altri nel browser integrato'**
  String get moreWebHubHint;

  /// No description provided for @siteEdhrec.
  ///
  /// In it, this message translates to:
  /// **'Statistiche e consigli per Commander'**
  String get siteEdhrec;

  /// No description provided for @siteMoxfield.
  ///
  /// In it, this message translates to:
  /// **'Deckbuilder e mazzi della community'**
  String get siteMoxfield;

  /// No description provided for @siteArchidekt.
  ///
  /// In it, this message translates to:
  /// **'Deckbuilder visuale'**
  String get siteArchidekt;

  /// No description provided for @siteGoldfish.
  ///
  /// In it, this message translates to:
  /// **'Metagame e prezzi'**
  String get siteGoldfish;

  /// No description provided for @siteCardmarket.
  ///
  /// In it, this message translates to:
  /// **'Compravendita carte in Europa'**
  String get siteCardmarket;

  /// No description provided for @siteCardtrader.
  ///
  /// In it, this message translates to:
  /// **'Marketplace di carte'**
  String get siteCardtrader;

  /// No description provided for @siteScryfall.
  ///
  /// In it, this message translates to:
  /// **'Ricerca carte avanzata'**
  String get siteScryfall;

  /// No description provided for @copyUrl.
  ///
  /// In it, this message translates to:
  /// **'Copia link'**
  String get copyUrl;

  /// No description provided for @urlCopied.
  ///
  /// In it, this message translates to:
  /// **'Link copiato'**
  String get urlCopied;

  /// No description provided for @openInBrowser.
  ///
  /// In it, this message translates to:
  /// **'Apri nel browser'**
  String get openInBrowser;

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @scanner.
  ///
  /// In it, this message translates to:
  /// **'Scanner carte'**
  String get scanner;

  /// No description provided for @scannerHint.
  ///
  /// In it, this message translates to:
  /// **'Riconosci una carta con la fotocamera e aggiungila subito'**
  String get scannerHint;

  /// No description provided for @scannerInstructions.
  ///
  /// In it, this message translates to:
  /// **'Inquadra la carta nel riquadro. Per le carte recenti bastano il codice del set e il numero in basso a sinistra.'**
  String get scannerInstructions;

  /// No description provided for @cameraError.
  ///
  /// In it, this message translates to:
  /// **'Fotocamera non disponibile: {error}'**
  String cameraError(String error);

  /// No description provided for @scanAgain.
  ///
  /// In it, this message translates to:
  /// **'Scansiona ancora'**
  String get scanAgain;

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
  /// **'Collezione, liste, mazzi e giocatori (con foto e audio) in un file .zip da salvare o inviare'**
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
  /// **'Mana Vault è Fan Content non ufficiale, consentito dalla Fan Content Policy. Non approvato né sponsorizzato da Wizards of the Coast. Parti dei materiali utilizzati sono di proprietà di Wizards of the Coast. ©Wizards of the Coast LLC. Dati e immagini delle carte forniti da Scryfall.'**
  String get aboutDisclaimer;

  /// No description provided for @aboutLicenses.
  ///
  /// In it, this message translates to:
  /// **'Licenze open source'**
  String get aboutLicenses;

  /// No description provided for @deckTags.
  ///
  /// In it, this message translates to:
  /// **'Tag dei mazzi'**
  String get deckTags;

  /// No description provided for @deckTagsHint.
  ///
  /// In it, this message translates to:
  /// **'Tag proposti per le carte di tutti i mazzi'**
  String get deckTagsHint;

  /// No description provided for @settingsDecks.
  ///
  /// In it, this message translates to:
  /// **'Mazzi'**
  String get settingsDecks;

  /// No description provided for @tagsTitle.
  ///
  /// In it, this message translates to:
  /// **'Tag'**
  String get tagsTitle;

  /// No description provided for @newTag.
  ///
  /// In it, this message translates to:
  /// **'Nuovo tag'**
  String get newTag;

  /// No description provided for @deleteTagConfirm.
  ///
  /// In it, this message translates to:
  /// **'Togliere «{name}» dall\'elenco? Le carte che lo usano lo mantengono.'**
  String deleteTagConfirm(String name);

  /// No description provided for @deckTagsReorderHint.
  ///
  /// In it, this message translates to:
  /// **'Tieni premuto e trascina per riordinare.'**
  String get deckTagsReorderHint;

  /// No description provided for @inDeck.
  ///
  /// In it, this message translates to:
  /// **'Nel mazzo'**
  String get inDeck;

  /// No description provided for @inCollection.
  ///
  /// In it, this message translates to:
  /// **'In collezione'**
  String get inCollection;

  /// No description provided for @ownedSummary.
  ///
  /// In it, this message translates to:
  /// **'{total} · {exact} di questa versione'**
  String ownedSummary(int total, int exact);

  /// No description provided for @changePrinting.
  ///
  /// In it, this message translates to:
  /// **'Cambia versione'**
  String get changePrinting;

  /// No description provided for @openCardDetail.
  ///
  /// In it, this message translates to:
  /// **'Scheda completa'**
  String get openCardDetail;

  /// No description provided for @viewAsGrid.
  ///
  /// In it, this message translates to:
  /// **'Visualizza come griglia'**
  String get viewAsGrid;

  /// No description provided for @viewAsList.
  ///
  /// In it, this message translates to:
  /// **'Visualizza come lista'**
  String get viewAsList;

  /// No description provided for @issueCardOutsideIdentity.
  ///
  /// In it, this message translates to:
  /// **'Fuori dall\'identità di colore del comandante'**
  String get issueCardOutsideIdentity;

  /// No description provided for @issueCardNotLegal.
  ///
  /// In it, this message translates to:
  /// **'Non legale in questo formato'**
  String get issueCardNotLegal;

  /// No description provided for @issueCardTooManyCopies.
  ///
  /// In it, this message translates to:
  /// **'{count} copie nel mazzo, massimo {max}'**
  String issueCardTooManyCopies(int count, int max);

  /// No description provided for @ownedShortExact.
  ///
  /// In it, this message translates to:
  /// **'possedute'**
  String get ownedShortExact;

  /// No description provided for @ownedShortOther.
  ///
  /// In it, this message translates to:
  /// **'altra stampa'**
  String get ownedShortOther;

  /// No description provided for @ownedShortMissing.
  ///
  /// In it, this message translates to:
  /// **'mancanti'**
  String get ownedShortMissing;

  /// No description provided for @ownershipLegend.
  ///
  /// In it, this message translates to:
  /// **'Verde: hai questa stampa · Giallo: hai la carta ma in un\'altra edizione · Rosso: ti manca'**
  String get ownershipLegend;

  /// No description provided for @deckCardCount.
  ///
  /// In it, this message translates to:
  /// **'{count} / {expected} carte'**
  String deckCardCount(int count, int expected);

  /// No description provided for @deckIssuesShort.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 problema} other{{count} problemi}}'**
  String deckIssuesShort(int count);

  /// No description provided for @trendNoDataSince.
  ///
  /// In it, this message translates to:
  /// **'Lo storico dei prezzi è iniziato il {date}. Scryfall aggiorna i prezzi una volta al giorno: le prime variazioni compariranno dopo il prossimo aggiornamento.'**
  String trendNoDataSince(String date);

  /// No description provided for @trendShortHistory.
  ///
  /// In it, this message translates to:
  /// **'Storico prezzi dal {date}: finché non copre l\'intervallo scelto, la variazione è calcolata da quel giorno.'**
  String trendShortHistory(String date);

  /// No description provided for @scannerNoText.
  ///
  /// In it, this message translates to:
  /// **'Nessun testo letto: avvicina la carta e tienila ferma.'**
  String get scannerNoText;

  /// No description provided for @scannerNoCode.
  ///
  /// In it, this message translates to:
  /// **'Testo letto, ma non trovo codice del set o nome.'**
  String get scannerNoCode;

  /// No description provided for @scannerReadNotFound.
  ///
  /// In it, this message translates to:
  /// **'Letto {text}: nessuna carta corrispondente'**
  String scannerReadNotFound(String text);

  /// No description provided for @scannerError.
  ///
  /// In it, this message translates to:
  /// **'Errore di lettura: {error}'**
  String scannerError(String error);

  /// No description provided for @players.
  ///
  /// In it, this message translates to:
  /// **'Giocatori'**
  String get players;

  /// No description provided for @playersHint.
  ///
  /// In it, this message translates to:
  /// **'Profili con mazzi, immagini e frasi per il Lifetap'**
  String get playersHint;

  /// No description provided for @playersEmpty.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi i tuoi amici: foto, mazzi che giocano, immagini e frasi da usare in partita.'**
  String get playersEmpty;

  /// No description provided for @newPlayer.
  ///
  /// In it, this message translates to:
  /// **'Nuovo giocatore'**
  String get newPlayer;

  /// No description provided for @playerName.
  ///
  /// In it, this message translates to:
  /// **'Nome del giocatore'**
  String get playerName;

  /// No description provided for @playerSummary.
  ///
  /// In it, this message translates to:
  /// **'{decks} mazzi · {images} immagini · {phrases} frasi'**
  String playerSummary(int decks, int images, int phrases);

  /// No description provided for @deletePlayerConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare «{name}» con mazzi, immagini e frasi?'**
  String deletePlayerConfirm(String name);

  /// No description provided for @fromGallery.
  ///
  /// In it, this message translates to:
  /// **'Dalla galleria'**
  String get fromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta una foto'**
  String get takePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi foto'**
  String get removePhoto;

  /// No description provided for @playerDecks.
  ///
  /// In it, this message translates to:
  /// **'Mazzi'**
  String get playerDecks;

  /// No description provided for @playerImages.
  ///
  /// In it, this message translates to:
  /// **'Immagini'**
  String get playerImages;

  /// No description provided for @playerPhrases.
  ///
  /// In it, this message translates to:
  /// **'Frasi'**
  String get playerPhrases;

  /// No description provided for @playerDecksEmpty.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi i mazzi che gioca: in partita il box mostrerà la loro illustrazione.'**
  String get playerDecksEmpty;

  /// No description provided for @playerImagesEmpty.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi immagini (facce, reazioni…) divise in positive, negative e neutre.'**
  String get playerImagesEmpty;

  /// No description provided for @playerPhrasesEmpty.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi frasi da far dire alla voce del telefono o registrate con il microfono.'**
  String get playerPhrasesEmpty;

  /// No description provided for @newPlayerDeck.
  ///
  /// In it, this message translates to:
  /// **'Nuovo mazzo'**
  String get newPlayerDeck;

  /// No description provided for @addImages.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi immagini'**
  String get addImages;

  /// No description provided for @newPhrase.
  ///
  /// In it, this message translates to:
  /// **'Nuova frase'**
  String get newPhrase;

  /// No description provided for @editPhrase.
  ///
  /// In it, this message translates to:
  /// **'Modifica frase'**
  String get editPhrase;

  /// No description provided for @deckNeverUsed.
  ///
  /// In it, this message translates to:
  /// **'Mai usato in partita'**
  String get deckNeverUsed;

  /// No description provided for @deckUsedTimes.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Usato 1 volta} other{Usato {count} volte}}'**
  String deckUsedTimes(int count);

  /// No description provided for @moments.
  ///
  /// In it, this message translates to:
  /// **'Momenti'**
  String get moments;

  /// No description provided for @filterAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get filterAll;

  /// No description provided for @deleteImageConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare l\'immagine? Le frasi abbinate restano, senza immagine.'**
  String get deleteImageConfirm;

  /// No description provided for @deletePhraseConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare la frase?'**
  String get deletePhraseConfirm;

  /// No description provided for @deletePlayerDeckConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il mazzo «{name}» dal giocatore?'**
  String deletePlayerDeckConfirm(String name);

  /// No description provided for @audioPhrase.
  ///
  /// In it, this message translates to:
  /// **'Audio'**
  String get audioPhrase;

  /// No description provided for @audioReady.
  ///
  /// In it, this message translates to:
  /// **'Audio pronto'**
  String get audioReady;

  /// No description provided for @phraseVoice.
  ///
  /// In it, this message translates to:
  /// **'Voce'**
  String get phraseVoice;

  /// No description provided for @phraseText.
  ///
  /// In it, this message translates to:
  /// **'Cosa dice'**
  String get phraseText;

  /// No description provided for @phraseCaption.
  ///
  /// In it, this message translates to:
  /// **'Didascalia (facoltativa)'**
  String get phraseCaption;

  /// No description provided for @record.
  ///
  /// In it, this message translates to:
  /// **'Registra'**
  String get record;

  /// No description provided for @stopRecording.
  ///
  /// In it, this message translates to:
  /// **'Stop'**
  String get stopRecording;

  /// No description provided for @importAudio.
  ///
  /// In it, this message translates to:
  /// **'Carica file'**
  String get importAudio;

  /// No description provided for @listen.
  ///
  /// In it, this message translates to:
  /// **'Ascolta'**
  String get listen;

  /// No description provided for @micPermissionDenied.
  ///
  /// In it, this message translates to:
  /// **'Serve il permesso del microfono per registrare.'**
  String get micPermissionDenied;

  /// No description provided for @none.
  ///
  /// In it, this message translates to:
  /// **'Nessuna'**
  String get none;

  /// No description provided for @playerVoice.
  ///
  /// In it, this message translates to:
  /// **'Voce'**
  String get playerVoice;

  /// No description provided for @playerVoiceHint.
  ///
  /// In it, this message translates to:
  /// **'Voce, tono e velocità con cui il telefono legge le sue frasi.'**
  String get playerVoiceHint;

  /// No description provided for @voicePitch.
  ///
  /// In it, this message translates to:
  /// **'Tono'**
  String get voicePitch;

  /// No description provided for @voiceRate.
  ///
  /// In it, this message translates to:
  /// **'Velocità'**
  String get voiceRate;

  /// No description provided for @voiceTestText.
  ///
  /// In it, this message translates to:
  /// **'Frase di prova'**
  String get voiceTestText;

  /// No description provided for @voiceSample.
  ///
  /// In it, this message translates to:
  /// **'Oddio che botta!'**
  String get voiceSample;

  /// No description provided for @pickCardArt.
  ///
  /// In it, this message translates to:
  /// **'Cerca carta'**
  String get pickCardArt;

  /// No description provided for @addPartner.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi partner'**
  String get addPartner;

  /// No description provided for @partner.
  ///
  /// In it, this message translates to:
  /// **'Partner'**
  String get partner;

  /// No description provided for @fromMyDecks.
  ///
  /// In it, this message translates to:
  /// **'Da un mio mazzo'**
  String get fromMyDecks;

  /// No description provided for @noDecksYet.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora creato mazzi.'**
  String get noDecksYet;

  /// No description provided for @linkedToDeck.
  ///
  /// In it, this message translates to:
  /// **'Collegato a «{name}»'**
  String linkedToDeck(String name);

  /// No description provided for @momentAny.
  ///
  /// In it, this message translates to:
  /// **'Qualsiasi'**
  String get momentAny;

  /// No description provided for @momentGameStart.
  ///
  /// In it, this message translates to:
  /// **'Inizio partita'**
  String get momentGameStart;

  /// No description provided for @momentTurnStart.
  ///
  /// In it, this message translates to:
  /// **'Inizio turno'**
  String get momentTurnStart;

  /// No description provided for @momentCommanderDealt.
  ///
  /// In it, this message translates to:
  /// **'Fa danni da comandante'**
  String get momentCommanderDealt;

  /// No description provided for @momentCommanderTaken.
  ///
  /// In it, this message translates to:
  /// **'Subisce danni da comandante'**
  String get momentCommanderTaken;

  /// No description provided for @momentNearDeath.
  ///
  /// In it, this message translates to:
  /// **'Vicino alla morte'**
  String get momentNearDeath;

  /// No description provided for @momentEliminated.
  ///
  /// In it, this message translates to:
  /// **'Eliminato'**
  String get momentEliminated;

  /// No description provided for @momentEliminates.
  ///
  /// In it, this message translates to:
  /// **'Elimina un avversario'**
  String get momentEliminates;

  /// No description provided for @momentMonarch.
  ///
  /// In it, this message translates to:
  /// **'Monarca / iniziativa'**
  String get momentMonarch;

  /// No description provided for @momentVictory.
  ///
  /// In it, this message translates to:
  /// **'Vittoria'**
  String get momentVictory;

  /// No description provided for @whoPlays.
  ///
  /// In it, this message translates to:
  /// **'Chi gioca'**
  String get whoPlays;

  /// No description provided for @whoPlaysHint.
  ///
  /// In it, this message translates to:
  /// **'Crea i profili dei giocatori per avere foto, mazzi e frasi in partita.'**
  String get whoPlaysHint;

  /// No description provided for @guestPlayer.
  ///
  /// In it, this message translates to:
  /// **'Ospite'**
  String get guestPlayer;

  /// No description provided for @tapToChoosePlayer.
  ///
  /// In it, this message translates to:
  /// **'Tocca per scegliere il giocatore'**
  String get tapToChoosePlayer;

  /// No description provided for @noDeck.
  ///
  /// In it, this message translates to:
  /// **'Nessun mazzo'**
  String get noDeck;

  /// No description provided for @turnTracking.
  ///
  /// In it, this message translates to:
  /// **'Segna i turni'**
  String get turnTracking;

  /// No description provided for @turnTrackingHint.
  ///
  /// In it, this message translates to:
  /// **'Evidenzia chi è di turno e attribuisce danni ed eliminazioni'**
  String get turnTrackingHint;

  /// No description provided for @turnN.
  ///
  /// In it, this message translates to:
  /// **'Turno {n}'**
  String turnN(int n);

  /// No description provided for @endTurn.
  ///
  /// In it, this message translates to:
  /// **'Passa'**
  String get endTurn;

  /// No description provided for @startTurn.
  ///
  /// In it, this message translates to:
  /// **'Inizio io'**
  String get startTurn;

  /// No description provided for @dealDamage.
  ///
  /// In it, this message translates to:
  /// **'Infliggi'**
  String get dealDamage;

  /// No description provided for @commanderDamageTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale da questo comandante: {total} / {lethal}'**
  String commanderDamageTotal(int total, int lethal);

  /// No description provided for @reactions.
  ///
  /// In it, this message translates to:
  /// **'Reazioni'**
  String get reactions;

  /// No description provided for @reactionsOn.
  ///
  /// In it, this message translates to:
  /// **'Facce e frasi dei giocatori attive'**
  String get reactionsOn;

  /// No description provided for @reactionsMuted.
  ///
  /// In it, this message translates to:
  /// **'In silenzio'**
  String get reactionsMuted;

  /// No description provided for @settingsGame.
  ///
  /// In it, this message translates to:
  /// **'Partita'**
  String get settingsGame;

  /// No description provided for @reactionsHint.
  ///
  /// In it, this message translates to:
  /// **'Durante la partita, a volte compare la faccia di un giocatore con una sua frase. Una sola reazione per volta.'**
  String get reactionsHint;

  /// No description provided for @reactionFrequency.
  ///
  /// In it, this message translates to:
  /// **'Frequenza delle reazioni'**
  String get reactionFrequency;

  /// No description provided for @frequencyOff.
  ///
  /// In it, this message translates to:
  /// **'Spente'**
  String get frequencyOff;

  /// No description provided for @frequencyRare.
  ///
  /// In it, this message translates to:
  /// **'Rare (1 su 5)'**
  String get frequencyRare;

  /// No description provided for @frequencyNormal.
  ///
  /// In it, this message translates to:
  /// **'Normali (1 su 3)'**
  String get frequencyNormal;

  /// No description provided for @frequencyOften.
  ///
  /// In it, this message translates to:
  /// **'Frequenti (1 su 2)'**
  String get frequencyOften;

  /// No description provided for @frequencyAlways.
  ///
  /// In it, this message translates to:
  /// **'Sempre'**
  String get frequencyAlways;

  /// No description provided for @reactionSpecialAlways.
  ///
  /// In it, this message translates to:
  /// **'Momenti speciali sempre'**
  String get reactionSpecialAlways;

  /// No description provided for @reactionSpecialAlwaysHint.
  ///
  /// In it, this message translates to:
  /// **'Eliminazioni e vittoria hanno sempre una reazione'**
  String get reactionSpecialAlwaysHint;

  /// No description provided for @reactionCooldown.
  ///
  /// In it, this message translates to:
  /// **'Pausa minima tra due reazioni'**
  String get reactionCooldown;

  /// No description provided for @secondsShort.
  ///
  /// In it, this message translates to:
  /// **'{s} s'**
  String secondsShort(int s);

  /// No description provided for @nearDeathThreshold.
  ///
  /// In it, this message translates to:
  /// **'Soglia \"vicino alla morte\"'**
  String get nearDeathThreshold;

  /// No description provided for @thresholdAuto.
  ///
  /// In it, this message translates to:
  /// **'Automatica'**
  String get thresholdAuto;

  /// No description provided for @voiceNamed.
  ///
  /// In it, this message translates to:
  /// **'Voce {code}'**
  String voiceNamed(String code);

  /// No description provided for @voiceMale.
  ///
  /// In it, this message translates to:
  /// **'maschile'**
  String get voiceMale;

  /// No description provided for @voiceFemale.
  ///
  /// In it, this message translates to:
  /// **'femminile'**
  String get voiceFemale;

  /// No description provided for @voiceOffline.
  ///
  /// In it, this message translates to:
  /// **'offline'**
  String get voiceOffline;

  /// No description provided for @voiceOnline.
  ///
  /// In it, this message translates to:
  /// **'serve internet'**
  String get voiceOnline;

  /// No description provided for @voicesUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Nessuna voce trovata per questa lingua.'**
  String get voicesUnavailable;

  /// No description provided for @voicesInstallHint.
  ///
  /// In it, this message translates to:
  /// **'Altre voci: Impostazioni Android → Sintesi vocale → Servizi vocali di Google → Installa dati vocali → Italiano.'**
  String get voicesInstallHint;

  /// No description provided for @voiceUseDefault.
  ///
  /// In it, this message translates to:
  /// **'Voce predefinita dell\'app'**
  String get voiceUseDefault;

  /// No description provided for @voicePhoneDefault.
  ///
  /// In it, this message translates to:
  /// **'Voce del telefono'**
  String get voicePhoneDefault;

  /// No description provided for @defaultVoice.
  ///
  /// In it, this message translates to:
  /// **'Voce predefinita'**
  String get defaultVoice;

  /// No description provided for @defaultVoiceHint.
  ///
  /// In it, this message translates to:
  /// **'Usata dai giocatori che non hanno scelto una voce'**
  String get defaultVoiceHint;

  /// No description provided for @momentDamageDealt.
  ///
  /// In it, this message translates to:
  /// **'Fa danni'**
  String get momentDamageDealt;

  /// No description provided for @momentDamageTaken.
  ///
  /// In it, this message translates to:
  /// **'Subisce danni'**
  String get momentDamageTaken;

  /// No description provided for @momentLifeGained.
  ///
  /// In it, this message translates to:
  /// **'Recupera vita'**
  String get momentLifeGained;

  /// No description provided for @moodPositive.
  ///
  /// In it, this message translates to:
  /// **'Positive'**
  String get moodPositive;

  /// No description provided for @moodNegative.
  ///
  /// In it, this message translates to:
  /// **'Negative'**
  String get moodNegative;

  /// No description provided for @moodNeutral.
  ///
  /// In it, this message translates to:
  /// **'Neutre'**
  String get moodNeutral;

  /// No description provided for @moodCategory.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get moodCategory;

  /// No description provided for @imageMoodTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Categoria dell\'immagine} other{Categoria delle {count} immagini}}'**
  String imageMoodTitle(int count);

  /// No description provided for @phraseTargetAgainst.
  ///
  /// In it, this message translates to:
  /// **'Contro chi'**
  String get phraseTargetAgainst;

  /// No description provided for @phraseTargetFrom.
  ///
  /// In it, this message translates to:
  /// **'Da chi'**
  String get phraseTargetFrom;

  /// No description provided for @phraseTargetAnyone.
  ///
  /// In it, this message translates to:
  /// **'Chiunque'**
  String get phraseTargetAnyone;

  /// No description provided for @phraseTargetHint.
  ///
  /// In it, this message translates to:
  /// **'Scegliendo un giocatore, la frase parte solo quando succede con lui, e più spesso delle altre.'**
  String get phraseTargetHint;

  /// No description provided for @reactionsInfo.
  ///
  /// In it, this message translates to:
  /// **'Come funziona'**
  String get reactionsInfo;

  /// No description provided for @infoImagesTitle.
  ///
  /// In it, this message translates to:
  /// **'Immagini: tre categorie'**
  String get infoImagesTitle;

  /// No description provided for @infoImagesBody.
  ///
  /// In it, this message translates to:
  /// **'Ogni immagine è positiva, negativa o neutra. Quando succede qualcosa in partita, compare un\'immagine a caso della categoria del momento; se non ce ne sono, la foto profilo.'**
  String get infoImagesBody;

  /// No description provided for @infoPhrasesTitle.
  ///
  /// In it, this message translates to:
  /// **'Frasi: legate ai momenti'**
  String get infoPhrasesTitle;

  /// No description provided for @infoPhrasesBody.
  ///
  /// In it, this message translates to:
  /// **'Ogni frase ha uno o più momenti. «Qualsiasi» è il jolly, usato quando per un momento non c\'è niente di specifico.'**
  String get infoPhrasesBody;

  /// No description provided for @infoTargetTitle.
  ///
  /// In it, this message translates to:
  /// **'Contro chi / Da chi'**
  String get infoTargetTitle;

  /// No description provided for @infoTargetBody.
  ///
  /// In it, this message translates to:
  /// **'Nei momenti con un altro giocatore (danni, eliminazioni) una frase può avere un bersaglio: parte solo con quel giocatore, e più spesso delle frasi generiche.'**
  String get infoTargetBody;

  /// No description provided for @infoGameTitle.
  ///
  /// In it, this message translates to:
  /// **'In partita'**
  String get infoGameTitle;

  /// No description provided for @infoGameBody.
  ///
  /// In it, this message translates to:
  /// **'Le variazioni di vita si valutano 2 secondi dopo l\'ultimo tocco. Ogni giocatore coinvolto può mostrare la sua faccia, ma parla uno solo. I danni normali sono attribuiti a chi è di turno: per questo conviene segnare i turni.'**
  String get infoGameBody;

  /// No description provided for @navHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @seeAll.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutto'**
  String get seeAll;

  /// No description provided for @yourDecks.
  ///
  /// In it, this message translates to:
  /// **'I tuoi mazzi'**
  String get yourDecks;

  /// No description provided for @homeGameHint.
  ///
  /// In it, this message translates to:
  /// **'Prepara il tavolo: giocatori, mazzi e punti vita.'**
  String get homeGameHint;

  /// No description provided for @homeGameLast.
  ///
  /// In it, this message translates to:
  /// **'Come l\'ultima volta: {players} giocatori, {life} punti vita'**
  String homeGameLast(int players, int life);

  /// No description provided for @homeGameSetup.
  ///
  /// In it, this message translates to:
  /// **'Prepara'**
  String get homeGameSetup;

  /// No description provided for @homeScanner.
  ///
  /// In it, this message translates to:
  /// **'Scanner'**
  String get homeScanner;

  /// No description provided for @homeTrends.
  ///
  /// In it, this message translates to:
  /// **'Trend'**
  String get homeTrends;

  /// No description provided for @homeMarket.
  ///
  /// In it, this message translates to:
  /// **'Mercato oggi'**
  String get homeMarket;

  /// No description provided for @paletteNotte.
  ///
  /// In it, this message translates to:
  /// **'Notte'**
  String get paletteNotte;

  /// No description provided for @paletteIsola.
  ///
  /// In it, this message translates to:
  /// **'Isola'**
  String get paletteIsola;

  /// No description provided for @palettePalude.
  ///
  /// In it, this message translates to:
  /// **'Palude'**
  String get palettePalude;

  /// No description provided for @paletteMontagna.
  ///
  /// In it, this message translates to:
  /// **'Montagna'**
  String get paletteMontagna;

  /// No description provided for @paletteForesta.
  ///
  /// In it, this message translates to:
  /// **'Foresta'**
  String get paletteForesta;

  /// No description provided for @palettePianura.
  ///
  /// In it, this message translates to:
  /// **'Pianura'**
  String get palettePianura;

  /// No description provided for @selectedCards.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 selezionata} other{{count} selezionate}}'**
  String selectedCards(int count);

  /// No description provided for @selectAll.
  ///
  /// In it, this message translates to:
  /// **'Seleziona tutto'**
  String get selectAll;

  /// No description provided for @moveSelection.
  ///
  /// In it, this message translates to:
  /// **'Sposta'**
  String get moveSelection;

  /// No description provided for @removeSelectedConfirm.
  ///
  /// In it, this message translates to:
  /// **'Rimuovere {count} carte dal mazzo?'**
  String removeSelectedConfirm(int count);

  /// No description provided for @tagSelectionHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca un tag per aggiungerlo a tutte le carte selezionate, di nuovo per toglierlo.'**
  String get tagSelectionHint;

  /// No description provided for @trendSortRelevance.
  ///
  /// In it, this message translates to:
  /// **'Rilevanza'**
  String get trendSortRelevance;

  /// No description provided for @trendSortRelevanceHint.
  ///
  /// In it, this message translates to:
  /// **'Variazione in € pesata dalla percentuale'**
  String get trendSortRelevanceHint;

  /// No description provided for @trendSortEuro.
  ///
  /// In it, this message translates to:
  /// **'Variazione €'**
  String get trendSortEuro;

  /// No description provided for @trendSortPercent.
  ///
  /// In it, this message translates to:
  /// **'Variazione %'**
  String get trendSortPercent;

  /// No description provided for @trendPriceRange.
  ///
  /// In it, this message translates to:
  /// **'Fascia di prezzo'**
  String get trendPriceRange;

  /// No description provided for @trendPriceRangeHint.
  ///
  /// In it, this message translates to:
  /// **'Solo le carte con prezzo attuale in questa fascia (vale anche per la Home).'**
  String get trendPriceRangeHint;

  /// No description provided for @trendNoLimit.
  ///
  /// In it, this message translates to:
  /// **'nessun limite'**
  String get trendNoLimit;

  /// No description provided for @apply.
  ///
  /// In it, this message translates to:
  /// **'Applica'**
  String get apply;

  /// No description provided for @arrangeSeats.
  ///
  /// In it, this message translates to:
  /// **'Cambia posti'**
  String get arrangeSeats;

  /// No description provided for @arrangeSeatsHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca due giocatori per scambiarli di posto'**
  String get arrangeSeatsHint;

  /// No description provided for @deckInGame.
  ///
  /// In it, this message translates to:
  /// **'Mazzo'**
  String get deckInGame;

  /// No description provided for @deckArtFromCard.
  ///
  /// In it, this message translates to:
  /// **'Illustrazione di una carta'**
  String get deckArtFromCard;

  /// No description provided for @tableLayoutHint.
  ///
  /// In it, this message translates to:
  /// **'Così siederete attorno al telefono. Tocca due posti nello schema per scambiarli; tocca un giocatore nell\'elenco per cambiarlo.'**
  String get tableLayoutHint;

  /// No description provided for @done.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get done;

  /// No description provided for @newFolder.
  ///
  /// In it, this message translates to:
  /// **'Nuova cartella'**
  String get newFolder;

  /// No description provided for @moveToFolder.
  ///
  /// In it, this message translates to:
  /// **'Sposta in cartella'**
  String get moveToFolder;

  /// No description provided for @copyToFolder.
  ///
  /// In it, this message translates to:
  /// **'Copia in cartella'**
  String get copyToFolder;

  /// No description provided for @duplicate.
  ///
  /// In it, this message translates to:
  /// **'Duplica'**
  String get duplicate;

  /// No description provided for @deckCopyName.
  ///
  /// In it, this message translates to:
  /// **'{name} (copia)'**
  String deckCopyName(String name);

  /// No description provided for @deckDuplicated.
  ///
  /// In it, this message translates to:
  /// **'Mazzo duplicato'**
  String get deckDuplicated;

  /// No description provided for @deleteFolderConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare la cartella «{name}»? I mazzi e le sottocartelle che contiene passano alla cartella superiore.'**
  String deleteFolderConfirm(String name);

  /// No description provided for @deleteDecksConfirm.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Eliminare 1 mazzo?} other{Eliminare {count} mazzi?}}'**
  String deleteDecksConfirm(int count);

  /// No description provided for @deleteFoldersNote.
  ///
  /// In it, this message translates to:
  /// **'Le cartelle eliminate lasciano mazzi e sottocartelle alla cartella superiore.'**
  String get deleteFoldersNote;

  /// No description provided for @folderSummary.
  ///
  /// In it, this message translates to:
  /// **'{decks, plural, =0{nessun mazzo} =1{1 mazzo} other{{decks} mazzi}}{folders, plural, =0{} =1{ · 1 cartella} other{ · {folders} cartelle}}'**
  String folderSummary(int decks, int folders);

  /// No description provided for @folderEmpty.
  ///
  /// In it, this message translates to:
  /// **'Cartella vuota.\nCrea un mazzo qui o spostaci quelli esistenti.'**
  String get folderEmpty;

  /// No description provided for @selectedItems.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 selezionato} other{{count} selezionati}}'**
  String selectedItems(int count);

  /// No description provided for @filterTypesHint.
  ///
  /// In it, this message translates to:
  /// **'Un tocco: richiesto. Due tocchi: escluso.'**
  String get filterTypesHint;

  /// No description provided for @typeMatchAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti i tipi'**
  String get typeMatchAll;

  /// No description provided for @typeMatchAny.
  ///
  /// In it, this message translates to:
  /// **'Almeno uno'**
  String get typeMatchAny;

  /// No description provided for @textMatchAll.
  ///
  /// In it, this message translates to:
  /// **'Tutte (E)'**
  String get textMatchAll;

  /// No description provided for @textMatchAny.
  ///
  /// In it, this message translates to:
  /// **'Almeno una (O)'**
  String get textMatchAny;

  /// No description provided for @textRuleContains.
  ///
  /// In it, this message translates to:
  /// **'Contiene (tocca per escludere)'**
  String get textRuleContains;

  /// No description provided for @textRuleExcludes.
  ///
  /// In it, this message translates to:
  /// **'Non contiene (tocca per includere)'**
  String get textRuleExcludes;

  /// No description provided for @textRuleHint.
  ///
  /// In it, this message translates to:
  /// **'es. pesca \"una carta\"'**
  String get textRuleHint;

  /// No description provided for @addTextRule.
  ///
  /// In it, this message translates to:
  /// **'Condizione'**
  String get addTextRule;

  /// No description provided for @filterPower.
  ///
  /// In it, this message translates to:
  /// **'Forza'**
  String get filterPower;

  /// No description provided for @filterToughness.
  ///
  /// In it, this message translates to:
  /// **'Costituzione'**
  String get filterToughness;

  /// No description provided for @filterSpecial.
  ///
  /// In it, this message translates to:
  /// **'Speciali'**
  String get filterSpecial;

  /// No description provided for @layoutTitle.
  ///
  /// In it, this message translates to:
  /// **'Disposizione'**
  String get layoutTitle;

  /// No description provided for @layoutRows.
  ///
  /// In it, this message translates to:
  /// **'Una per riga'**
  String get layoutRows;

  /// No description provided for @layoutColumns.
  ///
  /// In it, this message translates to:
  /// **'{count} colonne'**
  String layoutColumns(int count);

  /// No description provided for @addFilterIdentity.
  ///
  /// In it, this message translates to:
  /// **'Identità del comandante'**
  String get addFilterIdentity;

  /// No description provided for @addFilterLegal.
  ///
  /// In it, this message translates to:
  /// **'Legali in {format}'**
  String addFilterLegal(String format);

  /// No description provided for @addingTo.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi in: {board}'**
  String addingTo(String board);

  /// No description provided for @guessTitle.
  ///
  /// In it, this message translates to:
  /// **'Indovina la carta'**
  String get guessTitle;

  /// No description provided for @homeGuess.
  ///
  /// In it, this message translates to:
  /// **'Indovina'**
  String get homeGuess;

  /// No description provided for @guessInputHint.
  ///
  /// In it, this message translates to:
  /// **'Scrivi il nome di una carta…'**
  String get guessInputHint;

  /// No description provided for @guessAttempts.
  ///
  /// In it, this message translates to:
  /// **'Tentativo {count} di {max}'**
  String guessAttempts(int count, int max);

  /// No description provided for @guessAttemptsUnlimited.
  ///
  /// In it, this message translates to:
  /// **'Tentativo {count}'**
  String guessAttemptsUnlimited(int count);

  /// No description provided for @guessAttrColors.
  ///
  /// In it, this message translates to:
  /// **'Colori'**
  String get guessAttrColors;

  /// No description provided for @guessAttrManaValue.
  ///
  /// In it, this message translates to:
  /// **'Mana'**
  String get guessAttrManaValue;

  /// No description provided for @guessAttrTypes.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get guessAttrTypes;

  /// No description provided for @guessAttrSubtypes.
  ///
  /// In it, this message translates to:
  /// **'Sottotipi'**
  String get guessAttrSubtypes;

  /// No description provided for @guessAttrRarity.
  ///
  /// In it, this message translates to:
  /// **'Rarità'**
  String get guessAttrRarity;

  /// No description provided for @guessAttrYear.
  ///
  /// In it, this message translates to:
  /// **'Anno'**
  String get guessAttrYear;

  /// No description provided for @guessAttrPT.
  ///
  /// In it, this message translates to:
  /// **'F/C'**
  String get guessAttrPT;

  /// No description provided for @guessAttrPopularity.
  ///
  /// In it, this message translates to:
  /// **'EDHREC'**
  String get guessAttrPopularity;

  /// No description provided for @guessNextHint.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Prossimo aiuto dopo 1 errore} other{Prossimo aiuto dopo {count} errori}}'**
  String guessNextHint(int count);

  /// No description provided for @guessHintManaCost.
  ///
  /// In it, this message translates to:
  /// **'Costo di mana'**
  String get guessHintManaCost;

  /// No description provided for @guessHintText.
  ///
  /// In it, this message translates to:
  /// **'Testo'**
  String get guessHintText;

  /// No description provided for @guessHintFirstLetter.
  ///
  /// In it, this message translates to:
  /// **'Inizia con «{letter}»'**
  String guessHintFirstLetter(String letter);

  /// No description provided for @guessWon.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Indovinata al primo colpo!} other{Indovinata in {count} tentativi!}}'**
  String guessWon(int count);

  /// No description provided for @guessLost.
  ///
  /// In it, this message translates to:
  /// **'Era questa la carta'**
  String get guessLost;

  /// No description provided for @guessNewGame.
  ///
  /// In it, this message translates to:
  /// **'Nuova partita'**
  String get guessNewGame;

  /// No description provided for @guessGiveUp.
  ///
  /// In it, this message translates to:
  /// **'Arrenditi'**
  String get guessGiveUp;

  /// No description provided for @guessGiveUpConfirm.
  ///
  /// In it, this message translates to:
  /// **'Vuoi vedere la carta? La partita conta come persa.'**
  String get guessGiveUpConfirm;

  /// No description provided for @guessOpenCard.
  ///
  /// In it, this message translates to:
  /// **'Apri scheda'**
  String get guessOpenCard;

  /// No description provided for @guessEmptyPool.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta con queste impostazioni.\nAllarga i filtri.'**
  String get guessEmptyPool;

  /// No description provided for @guessAlready.
  ///
  /// In it, this message translates to:
  /// **'Già tentata'**
  String get guessAlready;

  /// No description provided for @guessFirstGuess.
  ///
  /// In it, this message translates to:
  /// **'Prova con una carta qualsiasi: ogni tentativo ti dice cosa ha in comune con quella nascosta.'**
  String get guessFirstGuess;

  /// No description provided for @guessSettingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni del gioco'**
  String get guessSettingsTitle;

  /// No description provided for @guessPoolSize.
  ///
  /// In it, this message translates to:
  /// **'Carte più giocate (classifica EDHREC)'**
  String get guessPoolSize;

  /// No description provided for @guessPoolAll.
  ///
  /// In it, this message translates to:
  /// **'Tutte'**
  String get guessPoolAll;

  /// No description provided for @guessPoolTop.
  ///
  /// In it, this message translates to:
  /// **'Prime {count}'**
  String guessPoolTop(int count);

  /// No description provided for @guessYears.
  ///
  /// In it, this message translates to:
  /// **'Anno della prima stampa'**
  String get guessYears;

  /// No description provided for @guessYearsRange.
  ///
  /// In it, this message translates to:
  /// **'dal {from} al {to}'**
  String guessYearsRange(int from, int to);

  /// No description provided for @guessFormat.
  ///
  /// In it, this message translates to:
  /// **'Legali in'**
  String get guessFormat;

  /// No description provided for @guessFormatAny.
  ///
  /// In it, this message translates to:
  /// **'Qualsiasi formato'**
  String get guessFormatAny;

  /// No description provided for @guessColors.
  ///
  /// In it, this message translates to:
  /// **'Colori (al massimo questi)'**
  String get guessColors;

  /// No description provided for @guessTypes.
  ///
  /// In it, this message translates to:
  /// **'Tipi (almeno uno; nessuno = tutti)'**
  String get guessTypes;

  /// No description provided for @guessMaxAttempts.
  ///
  /// In it, this message translates to:
  /// **'Tentativi'**
  String get guessMaxAttempts;

  /// No description provided for @guessUnlimited.
  ///
  /// In it, this message translates to:
  /// **'Illimitati'**
  String get guessUnlimited;

  /// No description provided for @guessHintEvery.
  ///
  /// In it, this message translates to:
  /// **'Aiuti'**
  String get guessHintEvery;

  /// No description provided for @guessHintEveryOff.
  ///
  /// In it, this message translates to:
  /// **'Disattivati'**
  String get guessHintEveryOff;

  /// No description provided for @guessHintEveryN.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Uno a ogni errore} other{Uno ogni {count} errori}}'**
  String guessHintEveryN(int count);

  /// No description provided for @guessPoolCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna carta possibile} =1{1 carta possibile} other{{count} carte possibili}}'**
  String guessPoolCount(int count);

  /// No description provided for @guessSaveAndNew.
  ///
  /// In it, this message translates to:
  /// **'Salva e nuova partita'**
  String get guessSaveAndNew;

  /// No description provided for @guessSettingsNote.
  ///
  /// In it, this message translates to:
  /// **'Le modifiche valgono dalla prossima partita.'**
  String get guessSettingsNote;

  /// No description provided for @guessStatsTitle.
  ///
  /// In it, this message translates to:
  /// **'Statistiche'**
  String get guessStatsTitle;

  /// No description provided for @guessStatsPlayed.
  ///
  /// In it, this message translates to:
  /// **'Partite'**
  String get guessStatsPlayed;

  /// No description provided for @guessStatsWinRate.
  ///
  /// In it, this message translates to:
  /// **'Vinte'**
  String get guessStatsWinRate;

  /// No description provided for @guessStatsStreak.
  ///
  /// In it, this message translates to:
  /// **'Serie'**
  String get guessStatsStreak;

  /// No description provided for @guessStatsBest.
  ///
  /// In it, this message translates to:
  /// **'Record'**
  String get guessStatsBest;

  /// No description provided for @guessStatsDistribution.
  ///
  /// In it, this message translates to:
  /// **'Tentativi per vittoria'**
  String get guessStatsDistribution;

  /// No description provided for @guessStatsLost.
  ///
  /// In it, this message translates to:
  /// **'Perse'**
  String get guessStatsLost;

  /// No description provided for @guessStatsReset.
  ///
  /// In it, this message translates to:
  /// **'Azzera statistiche'**
  String get guessStatsReset;

  /// No description provided for @guessHelpTitle.
  ///
  /// In it, this message translates to:
  /// **'Come si gioca'**
  String get guessHelpTitle;

  /// No description provided for @guessHelpIntro.
  ///
  /// In it, this message translates to:
  /// **'Indovina la carta nascosta. Scrivi il nome di una carta qualsiasi: per ogni caratteristica vedi quanto si avvicina a quella nascosta.'**
  String get guessHelpIntro;

  /// No description provided for @guessHelpMatch.
  ///
  /// In it, this message translates to:
  /// **'Uguale'**
  String get guessHelpMatch;

  /// No description provided for @guessHelpClose.
  ///
  /// In it, this message translates to:
  /// **'Vicino: in parte in comune, o differenza piccola'**
  String get guessHelpClose;

  /// No description provided for @guessHelpMiss.
  ///
  /// In it, this message translates to:
  /// **'Diverso'**
  String get guessHelpMiss;

  /// No description provided for @guessHelpArrows.
  ///
  /// In it, this message translates to:
  /// **'La carta nascosta ha un valore più alto (↑) o più basso (↓). Per EDHREC un numero più basso vuol dire più giocata.'**
  String get guessHelpArrows;

  /// No description provided for @guessHelpHints.
  ///
  /// In it, this message translates to:
  /// **'Dopo alcuni errori si sbloccano gli aiuti: illustrazione sfocata (sempre più nitida), costo di mana, testo e iniziale.'**
  String get guessHelpHints;

  /// No description provided for @guessYearsAny.
  ///
  /// In it, this message translates to:
  /// **'Tutti gli anni'**
  String get guessYearsAny;

  /// No description provided for @webAddCard.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi {name}'**
  String webAddCard(String name);

  /// No description provided for @webInDeck.
  ///
  /// In it, this message translates to:
  /// **'{count} nel mazzo'**
  String webInDeck(int count);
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
