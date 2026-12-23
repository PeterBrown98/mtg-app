# Specifica Tecnica — Mana Vault App (All-in-One)

Questo file contiene le specifiche architetturali, funzionali e di design per lo sviluppo dell'applicazione mobile **Mana Vault**. Segui rigorosamente queste linee guida per mantenere coerenza, prestazioni elevate e pulizia del codice.

> **Revisione 2 (2026-12-03):** introdotta la Data Pipeline su GitHub Actions (Fase 0), separazione `catalog.db` / `user.db`, schema normalizzato (carta logica vs stampa), bitmask per colori e legalità, supporto carte bifronte, liste custom, storico prezzi calcolato lato pipeline.

---

## 1. Visione e Principi Fondamentali

* **Nome:** *Mana Vault* (2026-12-04; prima "MTG Companion"): richiama il gioco e la carta omonima senza usare marchi di Wizards. Il package (`mtg_companion`) e l'identificativo Android restano invariati, così l'app si aggiorna sopra la versione installata.
* **Obiettivo:** Creare un'applicazione mobile cross-platform (iOS e Android) per giocatori di Magic: The Gathering che unisca deckbuilding, gestione collezione, ricerca avanzata, tracking dei prezzi/trend, Lifetap per partite e navigazione intelligente verso i principali portali MTG.
* **Destinatari:** uso personale e di un gruppo di amici. App **gratuita**, non commerciale.
* **Vincolo #0 — Costo Zero:** Nessun servizio a pagamento. Ogni componente (hosting dati, CI, librerie, API) deve rientrare in tier gratuiti senza carta di credito. Qualsiasi scelta che introduca un costo va segnalata esplicitamente prima di essere adottata.
* **Priorità #1 — Fluidità e UX (60/120 FPS):** L'app deve essere istantanea, minimale, elegante e priva di lag. Nessuna attesa di rete durante la ricerca o la navigazione nei mazzi (eccezione: le immagini delle carte, gestite con cache su disco).
* **Architettura Local-First:** Tutti i dati delle carte, i prezzi, i trend, i mazzi e la collezione risiedono localmente sul dispositivo. Nessun account, nessun server proprietario da mantenere. I dati di catalogo vengono pre-elaborati da un job automatico gratuito (GitHub Actions) e scaricati come file SQLite pronto all'uso.

---

## 2. Stack Tecnologico

### App (Flutter)
* **Framework:** Flutter (Dart).
* **State Management:** `flutter_riverpod` (con generatori `@riverpod`).
* **Database Locale:** `drift` + `sqlite3_flutter_libs` (SQLite recente, con FTS5 e tokenizer `trigram`).
* **Networking:** `dio` (download streaming del catalogo, con progress) + `crypto` (verifica SHA-256) + `archive`/`dart:io` gzip (decompressione).
* **Aggiornamento catalogo:** solo **controllo all'apertura dell'app**. L'aggiornamento in background (`workmanager`) è stato escluso: non serve per l'uso previsto.
* **Immagini:** `cached_network_image` (cache su disco delle immagini Scryfall).
* **Navigazione:** `go_router` con `StatefulShellRoute` (Bottom Navigation Bar persistente a 5 voci, solo icone: **Home · Cerca · Collezione · Mazzi · Impostazioni**).
* **Preferenze utente:** `shared_preferences` (lingua UI, lingua dati, tema, soglie trend).
* **WebView In-App:** `webview_flutter` (pacchetto ufficiale, più leggero di `flutter_inappwebview` e sufficiente per il browser integrato).
* **Camera & OCR (Fase Finale):** `camera` + `google_mlkit_text_recognition` (on-device, gratuito). Lo scanner scatta foto a intervalli (`takePicture`) invece di elaborare lo stream video: più lento di qualche centinaio di ms ma robusto su tutti i dispositivi (rotazione e formato gestiti da ML Kit).
* **Simboli:** i simboli di mana sono SVG ufficiali della simbologia Scryfall inclusi negli asset (`assets/mana/`, resi con `flutter_svg`); i simboli dei set sono gli SVG Scryfall (`sets.icon_svg_uri`) scaricati alla prima visualizzazione e tenuti in cache su disco (`flutter_cache_manager`).
* **Altro:** `wakelock_plus` (schermo acceso in partita), `share_plus` + `file_picker` (backup e CSV), `url_launcher`, `archive` (backup .zip).
* **Giocatori e reazioni:** `image_picker` (foto da galleria/fotocamera), `flutter_tts` (sintesi vocale di sistema, offline se la voce italiana è installata), `record` (registrazione dal microfono, permesso chiesto al primo uso), `audioplayers` (riproduzione degli audio). Tutti gratuiti e on-device.
* **Material:** da Flutter 3.47 Material è il pacchetto separato `material_ui` (import `package:material_ui/material_ui.dart`).
* **Provider:** i provider che restituiscono tipi generati da Drift sono scritti a mano (`StreamProvider`/`FutureProvider`), perché `riverpod_generator` non risolve i tipi generati nello stesso passaggio di build.

### Data Pipeline (GitHub Actions)
* **Linguaggio:** Python 3.12, librerie: `ijson` (parsing JSON in streaming, memoria costante), `requests`, `sqlite3` (stdlib).
* **Esecuzione:** GitHub Actions, workflow schedulato (cron). Gratuito: illimitato su repository pubblico, 2000 min/mese su privato (il job stimato richiede ~5-10 min/giorno → ~300 min/mese).
* **Distribuzione:** GitHub Releases di un repository **pubblico** (asset gratuiti, fino a 2 GB per file, nessun costo di banda).

---

## 3. Design System, Tema e Localizzazione

### Tema Visivo (UI/UX)
* **Stile:** Minimale, moderno, ispirato al design OLED Dark Mode (sfondo nero profondo `#0D0E12`, superfici elevate `#16181F`, bordi sottili `#262934`).
* **Temi (Impostazioni → Tema):** sei palette ispirate alle terre base, `AppPalette` in `lib/core/theme/app_theme.dart`: **Notte** (predefinito, nero OLED + viola/oro), **Isola** (blu notte + blu/acqua), **Palude** (nero-viola + lilla/verde acido), **Montagna** (brace + arancio/oro), **Foresta** (verde bosco + verde/ambra), **Pianura** (chiaro, pergamena + oro antico/blu). Ogni palette definisce sfondo, superfici, bordo, testo, accento (`primary`) e colore secondario (`secondary`). Verde/rosso di rialzi e ribassi e il giallo degli avvisi sono uguali in tutti i temi. Il vecchio "Chiaro" diventa Pianura.
* **Tipografia:** Sans-serif pulito (es. `Inter` o `Plus Jakarta Sans`, incluso come asset — niente download runtime) con numeri tabulari (`FontFeature.tabularFigures()`) per prezzi, punti vita e statistiche dei mazzi.
* **Logo e avvio:** il logo (carta inclinata con bordo dorato e scintilla, dentro un anello con cinque sfere nei colori del gioco) è disegnato in codice (`lib/shared/widgets/app_logo.dart`, `AppLogoPainter`): nessun file grafico da mantenere. Le icone Android (classica, adattiva, monocromatica per Android 13+) si rigenerano con `flutter test tool/render_icons_test.dart`. All'avvio: splash di sistema con il logo sul nero (Android 12+, `values-v31`), poi la schermata di caricamento Flutter con lo stesso logo animato (anello che ruota, scintilla che pulsa, carta che ondeggia) finché il catalogo non è pronto, per almeno 1,4 s.
* **Feedback Tattile:** `HapticFeedback` leggero sulle interazioni chiave (variazione punti vita nel Lifetap, aggiunta carta al mazzo, filtri).

### Lingua e Localizzazione (`l10n`)
* **Lingua Interfaccia (UI):** Italiano (default) e Inglese, selezionabile dalle impostazioni (`flutter_localizations` + file `.arb`).
* **Lingua Dati Carte:** Inglese (default) e Italiano, selezionabile indipendentemente dalla lingua dell'interfaccia.
  * *Implementazione dati:* le traduzioni italiane sono estratte dalla pipeline dal dataset `all_cards` e salvate **a livello di carta logica** (`oracle_id`) nella tabella `card_translations`, prendendo la stampa italiana più recente. In questo modo anche una ristampa mai uscita in italiano mostra il nome/testo italiano ufficiale. Fallback all'inglese solo se la carta non è mai stata stampata in italiano.

---

## 4. Architettura Dati

### 4.1 Due database separati
| File | Contenuto | Scrittura | Ciclo di vita |
|---|---|---|---|
| `catalog.db` | Carte, stampe, set, traduzioni, prezzi correnti, trend | Sola lettura per l'app | Sostituito **per intero** ad ogni aggiornamento (swap atomico) |
| `user.db` | Liste/collezione, mazzi | Lettura/scrittura | Mai toccato dagli aggiornamenti del catalogo. È l'oggetto del backup |

* L'app usa **due istanze Drift indipendenti** (`CatalogDatabase` in sola lettura e `UserDatabase`). Niente `ATTACH`: lo swap del catalogo si riduce a chiudere l'istanza, rinominare il file e riaprirla, senza rischio di lock. Le operazioni incrociate (possesso, costo per completare un mazzo) si fanno in Dart con query `IN (...)` sui due DB: un mazzo ha al massimo qualche centinaio di carte, quindi restano nell'ordine dei millisecondi.
* Per il catalogo, Drift **non** deve creare né migrare tabelle: lo schema è prodotto dalla pipeline, che imposta `PRAGMA user_version = schema_version`. Se coincide con lo `schemaVersion` di `CatalogDatabase`, Drift apre il file senza scritture; in caso contrario l'app mantiene il catalogo precedente e segnala che serve aggiornare l'app.

### 4.2 Data Pipeline (GitHub Actions)
Workflow schedulato (es. ogni 6 ore) nel repository del progetto:
1. Legge il manifest `https://api.scryfall.com/bulk-data` e confronta `updated_at` di `all_cards` con l'ultima build; se invariato, termina subito.
2. Scarica `all_cards` in streaming e lo elabora con `ijson` (memoria costante): costruisce `catalog.db` secondo lo schema §5.1 a partire dalle stampe inglesi (o della lingua unica disponibile), ed estrae le traduzioni italiane.
3. **Storico prezzi:** mantiene un `history.db` (persistito come asset di una release dedicata, scaricato e riaggiornato ad ogni run) con i prezzi giornalieri degli ultimi 90 giorni. Da questo calcola la tabella `price_trends` inclusa nel catalogo.
4. Costruisce gli indici e le tabelle FTS5, esegue `VACUUM` e `ANALYZE`, comprime il file in gzip.
5. Pubblica su GitHub Releases con tag fissi (asset sovrascritti ad ogni build): release `catalog` con `catalog.db.gz` + `manifest.json` (`catalog_version`, `schema_version`, `generated_at`, `scryfall_updated_at`, `size_bytes`, `sha256`, statistiche), release `history` con `history.db.gz`. Il manifest viene caricato per ultimo. URL stabile per l'app: `https://github.com/<utente>/<repo>/releases/download/catalog/manifest.json`.
   * Il repository deve essere **pubblico**: gli asset delle release di un repository privato richiedono autenticazione e l'app non potrebbe scaricarli.
6. **Keep-alive:** su repository pubblici GitHub disabilita i workflow schedulati dopo 60 giorni senza attività. Se l'ultimo commit ha più di 45 giorni, il workflow committa `pipeline/last_run.txt`.
7. Rispetta le linee guida API di Scryfall: header `User-Agent` identificativo e `Accept`, nessun uso commerciale dei dati.

> Lo storico prezzi inizia ad accumularsi dal primo giorno in cui la pipeline è attiva: per questo la Fase 0 va messa in produzione il prima possibile.

### 4.3 Aggiornamento lato app
1. All'apertura l'app scarica `manifest.json` (pochi KB).
2. Se `catalog_version` è più recente di quello locale: scarica `catalog.db.gz` in streaming con barra di avanzamento (in background, senza bloccare l'uso dell'app), verifica SHA-256, decomprime in un file temporaneo, verifica `meta.schema_version` e integrità (`PRAGMA quick_check`).
3. Swap atomico: chiusura di `CatalogDatabase` → rename del file → riapertura → invalidazione dei provider Riverpod che dipendono dal catalogo.
4. **Riconciliazione:** dopo lo swap, verifica che ogni riferimento in `user.db` esista nel nuovo catalogo; in caso contrario prova il match per (`set_code`, `collector_number`), altrimenti marca la riga come "carta non trovata" senza mai cancellarla.

### 4.4 Prezzi
* Fonte attuale: `prices.eur` / `prices.eur_foil` di Scryfall (prezzi trend **Cardmarket** per stampa, aggiornati ~1 volta al giorno).
* **Predisposizione CardTrader:** il layer prezzi è astratto tramite l'interfaccia `PriceProviderRepository`; la colonna `price_cardtrader_cents` è già presente nello schema.
* Tutti i prezzi sono salvati come **INTEGER in centesimi di euro** (niente errori di arrotondamento, meno spazio).

---

## 5. Schema Database

### Convenzioni
* **Colori (bitmask INTEGER):** `W=1, U=2, B=4, R=8, G=16`; incolore = `0`. Filtri: *esatti* `colors = m`; *inclusi* `(colors & m) = m`; *al massimo* `(colors & ~m) = 0`. Stessa codifica per `color_identity`.
* **Formati (bitmask INTEGER)**, ordine fisso dei bit: `0 standard, 1 pioneer, 2 modern, 3 legacy, 4 vintage, 5 commander, 6 pauper, 7 historic, 8 timeless, 9 brawl, 10 standardbrawl, 11 oathbreaker, 12 paupercommander, 13 duel, 14 premodern, 15 alchemy, 16 explorer, 17 gladiator, 18 penny, 19 predh`. Filtro "legale in X": `(legal_mask & (1<<X)) != 0`. Nuovi formati vanno aggiunti solo in coda.
* **Chiavi:** nel catalogo si usano ID interi surrogati per le join e per lo storico; gli UUID Scryfall restano come colonne `UNIQUE` per riferimenti esterni e per `user.db`.
* **Immagini:** gli URL Scryfall sono deterministici (`https://cards.scryfall.io/{size}/{front|back}/{u[0]}/{u[1]}/{uuid}.jpg`) e vengono costruiti nell'app a partire dall'UUID, senza salvarli nel DB. La pipeline verifica ad ogni build che la regola valga (statistica `image_url_mismatch` nel manifest).
* **Link esterni (non salvati, costruiti nell'app):**
  * Cardmarket prodotto: `https://www.cardmarket.com/it/Magic/Products?idProduct={cardmarket_id}`; se `cardmarket_id` manca, ricerca per nome `https://www.cardmarket.com/it/Magic/Products/Search?searchString={nome}`.
  * EDHREC carta: `https://edhrec.com/route/?cc={nome}` (stesso formato fornito da Scryfall).

> **Fonte di verità dello schema del catalogo:** [`pipeline/schema.sql`](pipeline/schema.sql). Le sezioni seguenti sono un riepilogo.

### 5.1 `catalog.db`

**`meta`** — `key` (TEXT PK), `value` (TEXT). Chiavi: `schema_version`, `catalog_version`, `generated_at`, `scryfall_updated_at`.

**`sets`** — `code` (TEXT PK), `name`, `set_type`, `released_at` (TEXT `YYYY-MM-DD`), `card_count`, `icon_svg_uri`.

**`oracle_cards`** (carta logica, ~30k righe)
* `id` (INTEGER PK)
* `oracle_uuid` (TEXT UNIQUE)
* `name` (TEXT, INDEX)
* `layout` (TEXT — normal, transform, modal_dfc, split, adventure, …)
* `mana_cost`, `cmc` (REAL, INDEX), `type_line`, `oracle_text`
* `power`, `toughness`, `loyalty`, `defense` (TEXT, NULLABLE)
* `colors` (INTEGER bitmask, INDEX), `color_identity` (INTEGER bitmask, INDEX)
* `keywords` (TEXT — JSON array, solo visualizzazione)
* `legal_mask` (INTEGER — le carte *restricted* contano come legali), `restricted_mask` (INTEGER)
* `edhrec_rank` (INTEGER, NULLABLE)
* `is_reserved` (BOOLEAN — Reserved List), `is_game_changer` (BOOLEAN — lista Game Changers dei bracket Commander)
* `default_printing_id` (INTEGER — stampa mostrata di default nei risultati)
* `min_price_eur_cents` (INTEGER, NULLABLE, INDEX — stampa più economica, per filtri e ordinamenti)

**`card_faces`** (solo per carte multi-faccia: transform, MDFC, split, adventure, flip)
* `oracle_id` (INTEGER FK), `face_index` (INTEGER), PK (`oracle_id`, `face_index`)
* `name`, `mana_cost`, `type_line`, `oracle_text`, `power`, `toughness`, `loyalty`, `defense`, `colors`

**`printings`** (singola stampa, ~100k righe)
* `id` (INTEGER PK)
* `scryfall_uuid` (TEXT UNIQUE)
* `oracle_id` (INTEGER FK, INDEX)
* `set_code` (TEXT, INDEX), `collector_number` (TEXT) — INDEX composto (`set_code`, `collector_number`)
* `lang` (TEXT — `en` se esiste la versione inglese; altrimenti la lingua dell'unica stampa disponibile, es. Foreign Black Border. Tra più lingue si preferisce quella con prezzo, poi l'italiano)
* `rarity` (TEXT), `released_at` (TEXT), `artist` (TEXT)
* `finishes` (INTEGER bitmask: `nonfoil=1, foil=2, etched=4`)
* `has_image`, `has_back_image` (BOOLEAN)
* `is_promo`, `is_full_art`, `is_textless` (BOOLEAN)
* `price_eur_cents`, `price_eur_foil_cents`, `price_cardtrader_cents` (INTEGER, NULLABLE)
* `cardmarket_id` (INTEGER, NULLABLE)

**`card_translations`** (nome completo della carta, es. `"Scopritore di Segreti // Insetto Aberrante"`)
* `oracle_id` (INTEGER FK), `lang` (TEXT, es. `it`), `name`, `type_line`, `text` (TEXT, NULLABLE)
* PK (`oracle_id`, `lang`)

**`card_face_translations`** (solo carte multi-faccia)
* `oracle_id`, `lang`, `face_index`, `name`, `type_line`, `text`
* PK (`oracle_id`, `lang`, `face_index`)

**Ricerca full-text (FTS5, a livello di carta logica)**
* `names_fts` — tokenizer `trigram`: `name`, `name_it` (anche nomi delle facce). Ricerca istantanea per sottostringa ("bolt" → "Lightning Bolt"). Per query < 3 caratteri si usa `name LIKE 'xx%'` sull'indice.
* `text_fts` — tokenizer `unicode61 remove_diacritics 2`: `type_line`, `oracle_text`, `type_line_it`, `text_it` (incluse le facce). Usato per filtri su tipo/sottotipo e testo nel box.

**`price_trends`** (calcolata dalla pipeline; solo stampe con prezzo ≥ 0,10 €)
* `printing_id` (INTEGER PK)
* `price_1d_cents`, `price_7d_cents`, `price_30d_cents` (INTEGER, NULLABLE — prezzo di 1/7/30 giorni fa)
* Le variazioni (assolute e %) si calcolano in query rispetto a `printings.price_eur_cents`.

### 5.2 `user.db`
I riferimenti al catalogo sono "leggeri" (nessuna FK tra i due file): `scryfall_uuid` + `oracle_uuid` + `set_code` + `collector_number`, per sopravvivere agli aggiornamenti del catalogo (§4.3, riconciliazione).

**`lists`**
* `id` (INTEGER PK), `name` (TEXT), `kind` (TEXT — `COLLECTION`, `WISHLIST`, `TRADE`, `CUSTOM`), `sort_order` (INTEGER), `created_at` (DATETIME)
* Al primo avvio vengono create le liste di sistema: *Collezione*, *Wishlist*, *Scambi*.

**`list_items`**
* `id` (INTEGER PK), `list_id` (INTEGER FK → `lists.id`, ON DELETE CASCADE)
* `scryfall_uuid` (TEXT), `oracle_uuid` (TEXT, INDEX), `set_code` (TEXT), `collector_number` (TEXT)
* `quantity` (INTEGER), `finish` (TEXT — `NONFOIL`, `FOIL`, `ETCHED`)
* `condition` (TEXT — NM, EX, GD, LP, PL, PO), `language` (TEXT — EN, IT, …)
* `is_orphan` (BOOLEAN — carta non più trovata nel catalogo)
* `added_at`, `updated_at` (DATETIME)
* UNIQUE (`list_id`, `scryfall_uuid`, `finish`, `condition`, `language`) → le aggiunte ripetute incrementano `quantity`.

**`decks`**
* `id` (INTEGER PK), `name`, `format` (TEXT), `description` (TEXT, NULLABLE), `cover_scryfall_uuid` (TEXT, NULLABLE), `sort_order`, `created_at`, `updated_at`

**`deck_folders`** (cartelle dei mazzi)
* `id` (INTEGER PK), `name`, `parent_id` (INTEGER, NULLABLE, FK → `deck_folders.id` — null = radice), `created_at`
* `decks.folder_id` (INTEGER, NULLABLE, FK → `deck_folders.id` ON DELETE SET NULL)

**`deck_cards`**
* `id` (INTEGER PK), `deck_id` (INTEGER FK → `decks.id`, ON DELETE CASCADE)
* `scryfall_uuid`, `oracle_uuid` (INDEX), `set_code`, `collector_number`
* `quantity` (INTEGER), `finish` (TEXT)
* `board` (TEXT — `MAIN`, `SIDEBOARD`, `MAYBEBOARD`, `COMMANDER`) — comandante, partner, companion e background stanno tutti qui (unica fonte di verità)
* `tags` (TEXT — array JSON di tag, es. `["Ramp","Draw"]`; una carta può averne più di uno)
* `is_orphan` (BOOLEAN)
* UNIQUE (`deck_id`, `scryfall_uuid`, `board`, `finish`)

**`deck_tags`** (elenco dei tag proposti, comune a tutti i mazzi, modificabile dalle Impostazioni)
* `id` (INTEGER PK), `name` (TEXT UNIQUE), `sort_order` (INTEGER)
* Default al primo avvio: Draw, Land, Ramp, +1/+1, Interaction, Recursion, Landfall, Support.
* Schema `user.db` v2: la vecchia colonna `category` è migrata in `tags`. Backup JSON v2 (`tags` per carta + `deck_tags`); i backup v1 restano importabili.

**`players`** (profili dei giocatori per il Lifetap, Modulo 7)
* `id` (INTEGER PK), `name`, `photo_file` (TEXT, NULLABLE — nome del file nella cartella `media/` dell'app), `color_index` (INTEGER), `tts_pitch` (REAL, default 1.0), `tts_rate` (REAL, default 0.5), `tts_voice` (TEXT, NULLABLE — nome della voce di sistema; null = voce predefinita dell'app), `created_at`

**`player_decks`** (mazzi giocati da un giocatore, con immagine per il box del Lifetap)
* `id` (INTEGER PK), `player_id` (FK → `players.id`, ON DELETE CASCADE), `name`
* Immagine: `scryfall_uuid` (TEXT, NULLABLE — illustrazione `art_crop` di una carta, es. il comandante), `partner_scryfall_uuid` (TEXT, NULLABLE — seconda illustrazione per i partner) oppure `image_file` (TEXT, NULLABLE — immagine caricata)
* `deck_id` (INTEGER, NULLABLE, FK → `decks.id` ON DELETE SET NULL — mazzo dell'app collegato)
* `last_used_at` (DATETIME, NULLABLE), `use_count` (INTEGER) — l'elenco è ordinato per ultimo utilizzo

**`player_media`** (immagini e frasi di un giocatore)
* `id` (INTEGER PK), `player_id` (FK → `players.id`, ON DELETE CASCADE), `kind` (TEXT — `IMAGE`, `PHRASE`)
* `text` (TEXT, NULLABLE — testo della frase: letto dalla sintesi vocale, o didascalia di un audio)
* `file` (TEXT, NULLABLE — immagine, o audio di una frase registrata/caricata)
* `mood` (TEXT, NULLABLE — solo immagini: categoria `positive`, `negative`, `neutral`)
* `moments` (TEXT — solo frasi: array JSON dei momenti, es. `["commanderDealt","eliminates"]`), `created_at`
* `target_player_id` (INTEGER, NULLABLE, FK → `players.id` ON DELETE SET NULL — solo frasi: la frase parte solo contro / a causa di quel giocatore)
* `image_id` (non più usato da v5: prima abbinava una frase a un'immagine; resta per compatibilità, sempre NULL)
* I file stanno in `<support>/media/`; eliminando la riga si elimina il file.
* Schema `user.db` v3 (v4: colonna `players.tts_voice`; v5: `mood` e `target_player_id`, categoria delle vecchie immagini dedotta dai loro momenti, `bigHit` → `damageTaken`; v6: `deck_folders` e `decks.folder_id`). Backup **v5 in formato .zip** (v5 aggiunge le cartelle dei mazzi) (`backup.json` + cartella `media/`); i backup precedenti (.zip v3 e `.json`) restano importabili.

---

## 6. Specifiche Dettagliate delle Funzionalità

### Home
* Prima tab e schermata d'avvio. Dall'alto: logo e nome; **scheda Partita** (se c'è una partita in corso: giocatori con punti vita, turno, "Riprendi"; altrimenti "Nuova partita", che con un tocco riparte dall'ultima configurazione salvata — `GameSetup` in `lib/features/lifetap/game_setup.dart` — e "Prepara" per la configurazione completa); **azioni rapide** (Scanner, Giocatori, Trend, Siti MTG, Indovina la carta); **I tuoi mazzi** (carosello con le illustrazioni, dal più recente); **Collezione** (valore, carte e carte diverse); **Mercato oggi** (3 rialzi e 3 ribassi delle ultime 24 ore, se c'è storico).
* Preparazione partita, Giocatori, Trend e Siti MTG sono pagine della Home (`/home/...`); le Impostazioni sono una tab.

### Modulo 1: Ricerca Avanzata & Dettaglio Carta
* **Barra di ricerca istantanea:** Ricerca per nome (IT/EN) con aggiornamento dei risultati ad ogni battitura (< 30ms via FTS5 `trigram`), con debounce minimo (~50ms) e query eseguite fuori dal thread UI.
* **Filtri granulari:** Colori (esatti, inclusi, al massimo — via bitmask), Identità di colore (Commander), Tipo/Sottotipo, Costo di Mana (CMC), Forza e Costituzione, Rarità, Espansione (Set), Formato legale (via bitmask), Testo nel box (FTS5), Speciali (Game Changer, Reserved List), Range di prezzo EUR.
  * **Tipi a tre stati:** un tocco = richiesto, due = escluso; con più tipi richiesti si sceglie "Tutti i tipi" o "Almeno uno". Sottotipi separati da virgola = alternative ("Elfo, Goblin").
  * **Testo della carta a condizioni:** più righe, ciascuna "contiene" (+) o "non contiene" (−); le condizioni incluse si combinano in **E** (tutte) o **O** (almeno una), le esclusioni valgono sempre. In una riga le parole vanno trovate in qualsiasi ordine (anche come inizio di parola), le parti "tra virgolette" sono frasi esatte. Ogni condizione è una sottoquery su `text_fts` (testo inglese e italiano), combinata in SQL.
  * **Forza/Costituzione:** solo valori numerici; per le carte multi-faccia basta una faccia (`card_faces`).
* **Scheda Dettaglio Carta:**
  * Visualizzazione immagine ad alta risoluzione (con flip animato per carte bifronte / MDFC, usando `has_back_image` e `card_faces`).
  * Selettore rapido di tutte le **versioni/ristampe** (stesso `oracle_id`) con confronto prezzi Cardmarket (Foil / Non-Foil).
  * Contatore immediato: *"Ne possiedi X nella tua collezione"* + pulsanti rapidi `+1 Collezione`, `+1 Wishlist`, `Aggiungi a Mazzo`.
  * **Link Intelligenti:** Pulsante diretto per aprire la carta/comandante su **EDHREC** o **Cardmarket** nel browser integrato.

### Modulo 2: Deckbuilder & Gestione Collezione
* **Deckbuilder:**
  * **Cartelle dei mazzi** (tabella `deck_folders`, sottocartelle a qualsiasi profondità; `decks.folder_id`): si entra toccando una cartella, percorso in alto, indietro = cartella superiore. Per ogni mazzo: rinomina, **duplica**, **copia in** cartella, **sposta in** cartella, elimina (anche dall'interno del mazzo). Per ogni cartella: rinomina, sposta (mai dentro sé stessa), elimina — mazzi e sottocartelle salgono di un livello, nulla va perso. Pressione prolungata = selezione multipla di mazzi e cartelle (sposta, duplica, elimina).
  * **Disposizione dell'elenco** (icona nella barra, salvata nelle preferenze `decks.columns`): una per riga, oppure tabella a 2 o 3 colonne, sia per le cartelle sia per i mazzi (riquadri con l'illustrazione di copertina).
  * **Aggiunta carte dal mazzo** (pannello di ricerca): intestazione con carte giocabili/richieste e valore; sezione di destinazione (Mazzo / Sideboard / Forse / Comandante, con i conteggi); filtri rapidi disattivabili "Identità del comandante" e "Legali in …"; risultati paginati con immagine, nome e costo, tipo (tradotto), **prezzo**, copie in collezione e copie già in altre sezioni. A destra un selettore − **N** + ben visibile con le copie nella sezione scelta (pressione prolungata su + = 4 copie, fuori dai formati singleton; il − toglie prima la stessa stampa); corona per aggiungere come comandante; tocco sulla riga = anteprima ingrandita.
  * Creazione mazzi con validazione regole formato (es. 100 carte singleton + identità colore per Commander, usando `color_identity` bitmask).
  * Raggruppamento per Tipo, Costo di Mana, Colore o Tag (una carta compare in ognuno dei suoi tag). Vista a **lista** compatta (illustrazione ritagliata `art_crop` grande con la quantità, nome, costo di mana; sotto simbolo del set colorato per rarità, pallino di possesso, tag come etichette colorate e prezzo) o a **griglia** di immagini.
  * **Selezione multipla:** pressione prolungata su una carta (lista o griglia) attiva la selezione; i tocchi successivi aggiungono/tolgono carte. Barra contestuale con conteggio, "Seleziona tutto", **sposta** in Mazzo / Sideboard / Forse / Comandante (le righe uguali si uniscono), **tag** (spuntato se tutte le selezionate lo hanno, trattino se solo alcune; tocco = aggiungi a tutte o togli) e rimozione. Indietro esce dalla selezione.
  * **Anteprima carta nel mazzo** (tap su una carta, stile ManaBox; si scorre lateralmente tra le carte del mazzo): immagine, nome, quantità modificabile, copie in collezione (totali e di questa stampa), selettore 2×2 Mazzo / Sideboard / Forse / Comandante, copie mancanti con costo, tag selezionabili dall'elenco comune con creazione di nuovi tag, **cambio versione** (griglia delle stampe), scheda completa, copertina, rimozione.
  * **Indicatore Possesso Intelligente:** Accanto ad ogni carta nel mazzo, un pallino/badge indica:
    * Verde: Possiedi questa esatta versione.
    * Giallo/Blu: Possiedi la carta, ma di un'altra edizione (match su `oracle_uuid`).
    * Grigio/Rosso: Non la possiedi (con calcolo automatico del **costo stimato per completare il mazzo**, usando `min_price_eur_cents`).
  * Statistiche visuali: Curva di mana, distribuzione colori (pip count vs fonti di mana), valore totale del mazzo (solo comandante + main: sideboard e forse esclusi).
  * Intestazione del mazzo in una sola sezione: formato, carte main/attese, valore, conteggi di possesso con legenda, avviso problemi cliccabile, schede Carte/Statistiche con vista e raggruppamento.
* **Collezione & Liste:**
  * Dashboard valore totale collezione, suddivisione per set/rarità.
  * Liste di sistema (Collezione, Wishlist, Scambi) + liste custom create dall'utente.
* **Import / Export (Backup & Condivisione):**
  * Export/Import completo di `user.db` (Liste + Mazzi) in `.json` per backup locale o trasferimento tra dispositivi (condivisione tramite share sheet di sistema).
  * Import/Export mazzi in formato testo standard MTG (`1 Sol Ring (CMM) 412`) e CSV compatibile con Moxfield/ManaBox (colonne Count, Name, Edition, Collector Number, Foil, Board, Tags, Scryfall ID; in import si riconoscono anche Section/Category e i nomi di sezione Commander/Sideboard/Maybeboard/Considering).

### Modulo 3: Lifetap Custom & Modulare
* **Setup Partita:** Selezione rapida da **2 a 6 giocatori**, punti vita iniziali (20, 30, 40, custom).
* **Layout Adattivo:** Griglia dinamica con rotazione automatica dei quadranti in base al numero di giocatori seduti al tavolo.
* **Funzionalità Core:**
  * Tap / Long-press (`+1` / `-1` e `+5` / `-5`) ultra-reattivo con preview numerica temporanea della variazione (es. `-7` che svanisce dopo 1.5s).
  * Tracciamento **Commander Damage** per singolo avversario (con avviso automatico a 21 danni).
  * Contatori standard: Veleno (Poison), Energia, Esperienza, Tasse Comandante, Monarca, Iniziativa, Giorno/Notte.
  * Utility tavolo: Tiro dadi (d4, d6, d8, d10, d12, d20), lancio moneta, selezione casuale del primo giocatore.
  * Schermo sempre acceso durante la partita (`wakelock_plus`).
* **Architettura Estensibile (Plugin Counters):**
  * I contatori secondari di ogni giocatore sono renderizzati da una lista di modelli `PlayerCounterWidget`. Questo permette di aggiungere in futuro meccaniche custom (es. Mana Pool flottante, contatore Storm, Radiazioni, effetti visivi custom) semplicemente registrando un nuovo widget nel registry senza modificare la UI principale.

### Modulo 4: Trend Carte (Market Movers)
* **Logica:** Confronta `printings.price_eur_cents` corrente con `price_trends.price_{1d|7d|30d}_cents` (intervalli **24h**, **7 giorni**, **30 giorni**). Finché lo storico è più corto dell'intervallo, la pipeline usa il prezzo più vecchio disponibile e l'app lo segnala (meta `history_since`). Lo storico avanza di un giorno per ogni aggiornamento prezzi di Scryfall (uno al giorno).
* **UI:** Due tab principali: **Top Rialzi (Winners)** e **Top Ribassi (Losers)**, top 100 con **una stampa per carta** (quella che si muove di più). Ordinamento predefinito **Rilevanza** = variazione in € × min(|variazione %|, 100%): pesa sia il valore sia la percentuale, così +100 € su una carta da 2000 € (+5%) vale come +5 € su una da 5 € (+100%) e i salti delle carte da pochi centesimi non dominano; in alternativa variazione in € o in %. **Fascia di prezzo** modificabile (slider a gradini da 0 € a nessun limite; predefinita 1–150 €, per escludere i pezzi da collezione), salvata nelle preferenze e usata anche dal "Mercato oggi" della Home. In ogni riga variazione in € in evidenza e percentuale sotto.

### Modulo 5: Browser In-App Intelligente
* **Hub Siti MTG:** Griglia di accesso rapido con icona e apertura in WebView integrata per:
  * **EDHREC** (`https://edhrec.com`)
  * **Moxfield** (`https://www.moxfield.com`)
  * **Archidekt** (`https://archidekt.com`)
  * **MTGGoldfish** (`https://www.mtggoldfish.com`)
  * **Cardmarket** (`https://www.cardmarket.com/it/Magic`)
  * **CardTrader** (`https://www.cardtrader.com/it`)
* **Navigazione Contestuale:**
  * Dalla scheda di una carta: apertura diretta su EDHREC (`https://edhrec.com/route/?cc={nome}`, vedi §5). Per i comandanti si costruisce `edhrec.com/commanders/<slug>` dal nome (minuscolo, spazi → `-`, rimozione punteggiatura/apostrofi; per le coppie partner `<slug1>-<slug2>`).
  * Il browser integrato è una pagina della tab Home (`/home/web/browse?url=…`), non a tutto schermo: la barra di navigazione resta visibile e, cambiando tab, il sito resta aperto dov'era (es. EDHREC nella Home e il mazzo nella tab Mazzi). I link si aprono con `go`: un nuovo link riusa la stessa pagina.
  * **Aggiunta al mazzo dal browser:** sulle pagine di una carta (EDHREC `cards/`, `commanders/`, `average-decks/`, `route/?cc=`; Scryfall `card/<set>/<numero>`) compare il pulsante "Aggiungi <carta>". Lo slug EDHREC si confronta con `edhrecSlug` dei nomi del catalogo; per le coppie di partner si propongono entrambe le carte. Il pannello mostra la carta (con link alla scheda), la sezione (Mazzo / Sideboard / Forse / Comandante) e i mazzi dal più recente, con le copie già presenti in ciascuno.
  * Zoom con due dita sempre attivo: dopo ogni caricamento si riscrive il meta viewport dei siti che lo bloccano (`user-scalable=no`, `maximum-scale=1`).
  * Dal browser integrato: barra superiore minimale con pulsante "Indietro", "Copia URL", "Apri nel browser di sistema" e "Chiudi". Il pulsante "Apri nel browser di sistema" è il fallback per i siti che bloccano le WebView (es. protezione Cloudflare su Cardmarket).

### Modulo 7: Giocatori & Reazioni (Lifetap personalizzato)
* **Sezione Giocatori** (dalla *Home*): elenco dei profili (foto, nome, riepilogo). La scheda di un giocatore ha un'intestazione (foto da galleria o fotocamera, nome, colore, voce: scelta tra le voci installate sul telefono — es. le voci italiane maschili di Google — più tono e velocità, con pulsante di prova) e tre schede:
  * **Mazzi:** nome + immagine (illustrazione di una carta cercata nel catalogo, opzionalmente con partner; immagine dalla galleria; oppure collegamento a un mazzo dell'app, che prende il comandante). Ordinati per ultimo utilizzo.
  * **Immagini:** divise in tre sezioni per **categoria** (😄 positive, 😱 negative, 😐 neutre). Non sono collegate alle frasi: in partita si pesca un'immagine a caso della categoria del momento.
  * **Frasi:** raggruppate per momento (sezioni richiudibili, momenti divisi per categoria; una frase con più momenti compare in ognuno). Una frase è un **testo letto dalla sintesi vocale** (con la voce del giocatore) oppure un **audio** registrato nell'app o caricato da file (con testo facoltativo come didascalia). Nei momenti con un altro giocatore può avere un **bersaglio** ("Contro chi" / "Da chi"): parte solo con quel giocatore, e più spesso delle frasi generiche. Ogni frase ha un pulsante **Ascolta**, sia nell'elenco sia nell'editor.
  * Pulsante **ⓘ Come funziona** nella scheda del giocatore: legenda della struttura.
* **Momenti** (chiavi stabili, elenco fisso nel codice ed estendibile), con la loro categoria:
  * Positivi: `damageDealt` (fa danni), `commanderDealt`, `lifeGained` (recupera vita), `eliminates`, `victory`, `monarch` (diventa monarca o prende l'iniziativa).
  * Negativi: `damageTaken` (subisce danni), `commanderTaken`, `nearDeath` (scende sotto la soglia, una volta), `eliminated`.
  * Neutri: `gameStart`, `turnStart`; più `any` (Qualsiasi — jolly delle frasi, usato quando per un momento non c'è niente di specifico).
  * Nessuna soglia sui danni o sulla vita: anche 1 punto conta. Con bersaglio: `damageDealt`, `commanderDealt`, `eliminates` (chi subisce), `damageTaken`, `commanderTaken`, `eliminated` (chi colpisce).
* **In partita:**
  * Preparazione: per ogni posto si sceglie un giocatore (o ospite), proposto con il suo ultimo mazzo; il box mostra l'illustrazione del mazzo. Uno **schema del tavolo** in miniatura (stessa disposizione della partita, `TablePreview`) mostra dove siede ognuno: toccando due posti si scambiano.
  * In partita: **Cambia posti** dal menu (si toccano due box per scambiarli; vita, contatori e danni seguono il giocatore, l'ordine dei turni segue i posti) e **cambio di mazzo** dalla scheda del giocatore (un suo mazzo, l'illustrazione di una carta o nessuno). Posti e mazzi cambiati vengono riportati nell'ultima configurazione, così "Nuova partita" riparte dal tavolo com'è.
  * Segna-turno (attivo di default; pulsante "Turno N · Passa" nel box di chi gioca, box attivo evidenziato, contatore turni utile anche per le terre). Il turno aumenta di 1 a ogni **giro completo**, contato a partire da chi ha iniziato (`firstPlayerId`; scelto col primo "Inizia" o con "Primo giocatore", correggibile finché nel primo giro nessuno ha passato); gli eliminati vengono saltati e, se è eliminato chi ha iniziato, il giro si chiude superando il suo posto. I danni normali vengono attribuiti a chi è di turno (se non è lui a perdere vita), così funzionano le frasi "G1 colpisce G2".
  * Danni da comandante trascinando dal ritratto del comandante di chi attacca al box di chi subisce (scia visiva), poi selettore rapido dei danni.
* **Motore delle reazioni:** le variazioni si valutano **a colpo concluso** (2 s dopo l'ultimo tocco: 4 tocchi di fila sono un colpo solo). Ogni giocatore coinvolto prende il momento con più precedenza (es. elimina > fa danni) e tira il suo dado (probabilità configurata; con una frase con bersaglio pronta il dado si tira "due volte", 1-(1-p)²; i momenti speciali possono partire sempre). Chi supera il tiro mostra la sua **faccia** (immagine a caso della categoria del momento, altrimenti la foto profilo), ma parla **uno solo**: prima chi ha una frase con bersaglio, poi i momenti speciali, poi chiunque abbia frasi (mai la stessa frase dell'ultima volta). Es. G1 colpisce G2: possono comparire la faccia felice di G1 e quella triste di G2, con l'audio di uno dei due; danni a tutti: più facce, una frase. Visualizzazione minimal: nuvoletta dentro il box di ciascuno (faccia rotonda con anello del suo colore; frase solo per chi parla), già orientata verso di lui; si chiude a fine frase o con un tocco. Anti-caos: pausa minima tra due reazioni, una reazione non interrompe quella in corso.
* **Implementazione:** riconoscimento dei momenti (`GameEventDetector`, produce `Actor(posto, momento, altro giocatore)`) e scelta della reazione (`ReactionPicker`, produce `Reaction` con le facce e la frase) sono logica pura e testata in `lib/features/lifetap/reactions/reaction_engine.dart`; l'annulla non genera reazioni. Nella partita salvata ogni posto conserva una copia dell'aspetto del profilo (`SeatLook`: foto, mazzo, illustrazione), così la partita non dipende dal database.
* **Impostazioni → Partita:** voce predefinita (per i giocatori senza voce scelta), frequenza reazioni (spente, 1/5, 1/3 predefinita, 1/2, sempre), momenti speciali sempre (eliminato, elimina, vittoria), pausa minima, soglia "vicino alla morte" (automatica: 15 con 40 punti vita, 5 altrimenti), muto rapido dal menu della partita.

### Modulo 8: Indovina la carta (minigioco)
* Dalla Home (azione rapida "Indovina", rotta `/home/guess`). Gioco a indizi in stile Wordle, tutto offline sul catalogo: si pesca una carta nascosta a caso (una nuova a ogni partita) e si tenta scrivendo il nome di una carta qualsiasi (suggerimenti dalla ricerca per nome, IT/EN).
* **Indizi per ogni tentativo** (8 caselle, verde = uguale, giallo = vicino, rosso = diverso, ↑/↓ = la carta nascosta ha un valore più alto/basso): Colori (giallo se in parte in comune), Valore di mana (vicino ±1), Tipo (supertipi + tipi della prima faccia; giallo se almeno un tipo non-supertipo in comune), Sottotipi, Rarità della stampa predefinita (comune < non comune < rara < mitica < speciale; vicino ±1), Anno della prima stampa (vicino ±2), Forza/Costituzione (frecce separate; due non-creature = verde), Popolarità EDHREC (posizione; vicino entro il 10% o 25 posizioni).
* **Aiuti** sbloccati ogni N errori, nell'ordine: illustrazione `art_crop` sfocata (sempre più nitida), costo di mana, testo con il nome nascosto (anche facce e nome breve dei leggendari), iniziale.
* **Impostazioni** (preferenze `guess.settings`): prime N carte per classifica EDHREC (100 … 10.000 o tutte; predefinito 2000), anni della prima stampa (da/a), legalità in un formato, colori ammessi ("al massimo", più incolore), tipi (almeno uno), tentativi (5 … 30 o illimitati; predefinito 15), aiuti ogni N errori (predefinito 3, 0 = nessuno). Il gruppo esclude pedine, carte digitali e non ufficiali (deve essere legale in almeno un formato cartaceo). Valgono dalla partita successiva; il pannello mostra quante carte sono possibili.
* Partita in corso salvata (`guess.game`, solo gli id) e statistiche (`guess.stats`: partite, % vinte, serie, record, tentativi per vittoria). Arrendersi o iniziarne un'altra a metà conta come sconfitta.
* Logica pura e testata in `lib/features/guess_card/data/guess_logic.dart`, query in `guess_repository.dart`.

### Modulo 6: Scanner Carte (Priorità Bassa — Fase Finale)
* **Pipeline di Riconoscimento:**
  1. Preview fotocamera con riquadro guida proporzionato a una carta MTG.
  2. Estrazione testo tramite `google_mlkit_text_recognition` focalizzata su: area superiore (Titolo carta) e area inferiore sinistra (Set Code + Collector Number, presenti solo sulle carte con frame dal 2014 circa in poi).
  3. Query immediata sul DB locale (`WHERE set_code = ? AND collector_number = ?`), con fallback fuzzy match sul nome (`names_fts` trigram) per carte più vecchie o lettura parziale.
  4. Overlay istantaneo con la versione esatta riconosciuta, prezzo Cardmarket attuale e pulsanti rapidi: `+ Collezione`, `+ Wishlist`, `+ Mazzo`.

---

## 7. Struttura Repository

```text
/                          # Root progetto Flutter
├── .github/workflows/
│   └── build_catalog.yml  # Workflow schedulato della Data Pipeline
├── pipeline/              # Data Pipeline Python (vedi pipeline/README.md)
│   ├── mtgcatalog/        # transform, builder, history, package, CLI (python -m mtgcatalog)
│   ├── schema.sql         # Schema di catalog.db (fonte di verità condivisa con l'app)
│   ├── requirements.txt
│   └── tests/             # pytest + fixture di carte reali
├── lib/
│   ├── core/
│   │   ├── config/        # URL e percorsi dei file (AppConfig, AppPaths)
│   │   ├── database/      # Drift: CatalogDatabase (sola lettura, query FTS5) e UserDatabase (tabelle, DAO, migrazioni)
│   │   ├── catalog_sync/  # Manifest check, download streaming, verifica SHA-256, swap atomico, riconciliazione
│   │   ├── router/        # GoRouter con StatefulShellRoute e redirect all'onboarding
│   │   ├── settings/      # Preferenze utente (tema, lingua UI, lingua dati carte)
│   │   ├── services/      # Import/Export JSON & CSV & testo MTG, PriceProviderRepository
│   │   ├── theme/         # Dark/Light theme, palette colori, tipografia
│   │   └── l10n/          # File ARB (app_it.arb, app_en.arb) + codice generato
│   ├── features/
│   │   ├── onboarding/    # Primo download del catalogo
│   │   ├── settings/      # Impostazioni, info catalogo, disclaimer e licenze
│   │   ├── home/          # Home: partita, azioni rapide, mazzi recenti, collezione, mercato
│   │   ├── cards_search/  # Ricerca istantanea, filtri avanzati, dettaglio carta
│   │   ├── collection/    # Liste, collezione, wishlist, statistiche valore
│   │   ├── deckbuilder/   # Creazione/modifica mazzi, controllo possesso, curva mana
│   │   ├── lifetap/       # Schermata gioco, layout 2-6 giocatori, counter modulari, reazioni
│   │   ├── players/       # Profili giocatori: mazzi, immagini, frasi, voce
│   │   ├── market_trends/ # Dashboard rialzi/ribassi
│   │   ├── web_hub/       # Browser in-app e link rapidi siti MTG
│   │   ├── guess_card/    # Minigioco "Indovina la carta"
│   │   └── scanner/       # Fotocamera + ML Kit OCR
│   ├── shared/
│   │   └── widgets/       # Componenti UI riutilizzabili (CardTile, ManaSymbols, ecc.)
│   └── main.dart
└── test/
```

---

## 8. Distribuzione (a costo zero)

* **Android:** APK firmato distribuito direttamente agli amici (es. tramite GitHub Releases). Gratuito.
* **iOS:** la compilazione richiede un Mac con Xcode. Senza Apple Developer Program (99 $/anno, **escluso dal vincolo costo zero**) l'installazione è possibile solo via Xcode con Apple ID gratuito, con scadenza dell'app ogni 7 giorni. Il supporto iOS resta nel codice (Flutter), ma la distribuzione iOS è da valutare separatamente.
* **Disclaimer:** l'app è Fan Content non ufficiale, conforme alla *Wizards of the Coast Fan Content Policy*; dati e immagini forniti da Scryfall. Inserire il disclaimer nella schermata Info/Impostazioni.

---

## 9. Roadmap di Sviluppo Incrementale

Sviluppa il progetto seguendo rigorosamente queste fasi, verificando che ogni fase compili senza errori, abbia test sulle parti logiche e sia fluida prima di passare alla successiva:

> **Stato (2026-12-04):** Fasi 0–7 implementate (fase 7 — Giocatori & Reazioni — in prova sul dispositivo). Pipeline in produzione su GitHub Actions; app testata su Android (OnePlus, Android 15). Scanner e browser integrato verificati sul dispositivo (lo scanner in release richiede le regole R8 `-keep` per ML Kit in `android/app/proguard-rules.pro`). I trend di prezzo si popolano man mano che la pipeline accumula storico.
>
> **Scelte di implementazione rilevanti:**
> * La scheda carta è registrata in ogni tab (`/<tab>/card/:id`) per non cambiare tab quando la si apre; partita e scanner sono rotte a tutto schermo fuori dalla barra di navigazione; il browser sta nella tab Home.
> * La partita in corso è salvata nelle preferenze (JSON) e sopravvive alla chiusura dell'app; annulla fino a 50 azioni.
> * Contatori del Lifetap estensibili tramite il registry `kPlayerCounters` (`lib/features/lifetap/model/counters.dart`).
> * CSV collezione: import di Moxfield/ManaBox (per Scryfall ID, set+numero o nome), export in formato Moxfield con colonna aggiuntiva `Scryfall ID`.

* **Fase 0 — Data Pipeline (da mettere in produzione per prima):**
  * Package Python `pipeline/mtgcatalog` (streaming `ijson` in un'unica passata, schema `pipeline/schema.sql`, traduzioni IT, FTS5, `history.db`, `price_trends`).
  * Test sull'output (conteggi, carte bifronte, traduzioni, bitmask).
  * Workflow GitHub Actions schedulato, pubblicazione su Releases con `manifest.json`, keep-alive.
* **Fase 1 — Fondamenta App & Sync Catalogo:**
  * Setup progetto Flutter, Riverpod, GoRouter, Drift (`CatalogDatabase` + `UserDatabase`) e tema OLED Dark.
  * Modulo `catalog_sync`: manifest check, download con progress, verifica, swap atomico, riconciliazione.
  * Schermata di onboarding/primo download con barra di avanzamento.
* **Fase 2 — Ricerca Avanzata & Scheda Carta:**
  * UI di ricerca con filtri completi, elenco risultati virtualizzato (`ListView.builder` / `GridView.builder` ottimizzati) e scheda dettaglio carta con selettore edizioni, flip DFC e prezzi Cardmarket.
* **Fase 3 — Collezione, Liste & Deckbuilder:**
  * Implementazione `lists`, `list_items`, `decks`, `deck_cards`.
  * Logica di matching `oracle_uuid` tra mazzo e collezione (posseduta esatta vs altra edizione vs mancante) e costo per completare.
  * Funzioni di Export/Import JSON, formato testo MTG e CSV.
* **Fase 4 — Lifetap Modulare:**
  * Schermata di gioco 2-6 giocatori con rotazione quadranti, Commander Damage, dadi/moneta e architettura `PlayerCounterWidget` estensibile.
* **Fase 5 — Trend Carte & Browser In-App:**
  * Query delta prezzi (24h / 7g / 30g) su `price_trends` e UI Market Movers.
  * Hub siti esterni + WebView integrata con deep-link contestuali dalle schede carta.
* **Fase 6 — Card Scanner:**
  * Integrazione fotocamera + ML Kit OCR per riconoscimento carta/set/numero e aggiunta rapida.
* **Fase 7 — Giocatori & Reazioni (Modulo 7):**
  * 7a: tabelle `players`, `player_decks`, `player_media` (user.db v3), sezione Giocatori con mazzi, immagini, frasi e prova voce; backup .zip.
  * 7b: Lifetap con giocatori e mazzi dai profili, illustrazioni nei box, segna-turno, danni da comandante trascinando.
  * 7c: motore delle reazioni (logica testata), overlay, voce/audio, impostazioni Partita.
