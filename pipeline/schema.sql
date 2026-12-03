-- Schema di catalog.db (fonte di verità condivisa tra pipeline e app).
-- Incrementare SCHEMA_VERSION in mtgcatalog/constants.py ad ogni modifica incompatibile.
-- Convenzioni: bitmask colori W=1 U=2 B=4 R=8 G=16; prezzi in centesimi di euro;
-- booleani come INTEGER 0/1; date come TEXT 'YYYY-MM-DD'.

CREATE TABLE meta (
    "key" TEXT PRIMARY KEY,   -- tra virgolette: "key" è una parola riservata per il parser di Drift
    value TEXT NOT NULL
) WITHOUT ROWID;

CREATE TABLE sets (
    code         TEXT PRIMARY KEY,
    name         TEXT NOT NULL,
    set_type     TEXT,
    released_at  TEXT,
    card_count   INTEGER,
    icon_svg_uri TEXT
) WITHOUT ROWID;

-- Carta logica (una riga per oracle_id).
CREATE TABLE oracle_cards (
    id                  INTEGER PRIMARY KEY,
    oracle_uuid         TEXT NOT NULL UNIQUE,
    name                TEXT NOT NULL COLLATE NOCASE,
    layout              TEXT NOT NULL,
    mana_cost           TEXT,
    cmc                 REAL NOT NULL DEFAULT 0,
    type_line           TEXT NOT NULL DEFAULT '',
    oracle_text         TEXT,
    power               TEXT,
    toughness           TEXT,
    loyalty             TEXT,
    defense             TEXT,
    colors              INTEGER NOT NULL DEFAULT 0,
    color_identity      INTEGER NOT NULL DEFAULT 0,
    keywords            TEXT,              -- JSON array, solo visualizzazione
    legal_mask          INTEGER NOT NULL DEFAULT 0,  -- legale o ristretta
    restricted_mask     INTEGER NOT NULL DEFAULT 0,
    edhrec_rank         INTEGER,
    is_reserved         INTEGER NOT NULL DEFAULT 0,
    is_game_changer     INTEGER NOT NULL DEFAULT 0,
    default_printing_id INTEGER,
    min_price_eur_cents INTEGER
);
CREATE INDEX idx_oracle_name           ON oracle_cards(name);
CREATE INDEX idx_oracle_cmc            ON oracle_cards(cmc);
CREATE INDEX idx_oracle_colors         ON oracle_cards(colors);
CREATE INDEX idx_oracle_color_identity ON oracle_cards(color_identity);
CREATE INDEX idx_oracle_min_price      ON oracle_cards(min_price_eur_cents);

-- Facce delle carte multi-faccia (transform, modal_dfc, split, adventure, flip...).
CREATE TABLE card_faces (
    oracle_id   INTEGER NOT NULL REFERENCES oracle_cards(id),
    face_index  INTEGER NOT NULL,
    name        TEXT NOT NULL,
    mana_cost   TEXT,
    type_line   TEXT,
    oracle_text TEXT,
    power       TEXT,
    toughness   TEXT,
    loyalty     TEXT,
    defense     TEXT,
    colors      INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (oracle_id, face_index)
) WITHOUT ROWID;

-- Singola stampa. In presenza di versione inglese si tiene quella; altrimenti
-- (es. Foreign Black Border) la stampa in lingua originale, indicata da `lang`.
CREATE TABLE printings (
    id                     INTEGER PRIMARY KEY,
    scryfall_uuid          TEXT NOT NULL UNIQUE,
    oracle_id              INTEGER NOT NULL REFERENCES oracle_cards(id),
    set_code               TEXT NOT NULL,
    collector_number       TEXT NOT NULL,
    lang                   TEXT NOT NULL,
    rarity                 TEXT,
    released_at            TEXT,
    artist                 TEXT,
    finishes               INTEGER NOT NULL DEFAULT 0,  -- nonfoil=1 foil=2 etched=4
    has_image              INTEGER NOT NULL DEFAULT 1,
    has_back_image         INTEGER NOT NULL DEFAULT 0,
    is_promo               INTEGER NOT NULL DEFAULT 0,
    is_full_art            INTEGER NOT NULL DEFAULT 0,
    is_textless            INTEGER NOT NULL DEFAULT 0,
    price_eur_cents        INTEGER,
    price_eur_foil_cents   INTEGER,
    price_cardtrader_cents INTEGER,
    cardmarket_id          INTEGER
);
CREATE INDEX idx_printings_oracle   ON printings(oracle_id);
CREATE INDEX idx_printings_set_cn   ON printings(set_code, collector_number);
CREATE INDEX idx_printings_price    ON printings(price_eur_cents);

-- Traduzioni a livello di carta logica (nome completo, es. "A // B").
CREATE TABLE card_translations (
    oracle_id INTEGER NOT NULL REFERENCES oracle_cards(id),
    lang      TEXT NOT NULL,
    name      TEXT NOT NULL,
    type_line TEXT,
    text      TEXT,
    PRIMARY KEY (oracle_id, lang)
) WITHOUT ROWID;

-- Traduzioni delle singole facce (solo carte multi-faccia).
CREATE TABLE card_face_translations (
    oracle_id  INTEGER NOT NULL REFERENCES oracle_cards(id),
    lang       TEXT NOT NULL,
    face_index INTEGER NOT NULL,
    name       TEXT NOT NULL,
    type_line  TEXT,
    text       TEXT,
    PRIMARY KEY (oracle_id, lang, face_index)
) WITHOUT ROWID;

-- Prezzo (non-foil) di 1/7/30 giorni fa, per le stampe con prezzo >= soglia.
CREATE TABLE price_trends (
    printing_id     INTEGER PRIMARY KEY REFERENCES printings(id),
    price_1d_cents  INTEGER,
    price_7d_cents  INTEGER,
    price_30d_cents INTEGER
);

-- Ricerca full-text, rowid = oracle_cards.id. Tabelle "contentless": servono solo per MATCH.
-- Per query < 3 caratteri usare `oracle_cards.name LIKE 'xx%'`.
CREATE VIRTUAL TABLE names_fts USING fts5(
    name, name_it,
    content = '',
    tokenize = 'trigram remove_diacritics 1'
);
CREATE VIRTUAL TABLE text_fts USING fts5(
    type_line, oracle_text, type_line_it, text_it,
    content = '',
    tokenize = 'unicode61 remove_diacritics 2'
);
