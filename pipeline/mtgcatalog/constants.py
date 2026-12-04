"""Costanti condivise con l'app: qualsiasi modifica qui va riportata anche lato Dart."""

from pathlib import Path

# Incrementare ad ogni modifica incompatibile di schema.sql.
SCHEMA_VERSION = 1

SCHEMA_PATH = Path(__file__).resolve().parent.parent / "schema.sql"

USER_AGENT = "MTGCompanionPipeline/0.1"

COLOR_BITS = {"W": 1, "U": 2, "B": 4, "R": 8, "G": 16}

# Ordine dei bit dei formati: aggiungere nuovi formati SOLO in coda.
FORMATS = [
    "standard",         # 0
    "pioneer",          # 1
    "modern",           # 2
    "legacy",           # 3
    "vintage",          # 4
    "commander",        # 5
    "pauper",           # 6
    "historic",         # 7
    "timeless",         # 8
    "brawl",            # 9
    "standardbrawl",    # 10
    "oathbreaker",      # 11
    "paupercommander",  # 12
    "duel",             # 13
    "premodern",        # 14
    "alchemy",          # 15
    "explorer",         # 16
    "gladiator",        # 17
    "penny",            # 18
    "predh",            # 19
]
FORMAT_BITS = {name: 1 << i for i, name in enumerate(FORMATS)}

FINISH_BITS = {"nonfoil": 1, "foil": 2, "etched": 4}

# Layout che non rappresentano carte giocabili (front_card = copertine delle buste Jumpstart).
EXCLUDED_LAYOUTS = {"token", "double_faced_token", "emblem", "art_series", "front_card"}

# Lingua delle traduzioni incluse nel catalogo.
TRANSLATION_LANGS = ("it",)

# Storico prezzi.
HISTORY_KEEP_DAYS = 90
HISTORY_MIN_PRICE_CENTS = 10
# (nome colonna, giorni fa, tolleranza in giorni se manca il dato esatto)
TREND_WINDOWS = [
    ("price_1d_cents", 1, 1),
    ("price_7d_cents", 7, 2),
    ("price_30d_cents", 30, 3),
]

# Tipi di set preferiti per scegliere la stampa "di default" di una carta.
PREFERRED_SET_TYPES = (
    "core", "expansion", "masters", "draft_innovation", "commander",
    "starter", "duel_deck", "planechase", "archenemy", "funny",
)
