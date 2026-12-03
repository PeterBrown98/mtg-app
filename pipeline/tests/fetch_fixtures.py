"""Scarica da Scryfall un piccolo campione di carte reali usato come fixture nei test.

Uso (solo quando serve rigenerare la fixture):
    python tests/fetch_fixtures.py

Il campione copre i casi delicati: carte bifronte (transform, MDFC), split,
adventure, reversible, stampe solo non-inglesi (FBB), traduzioni italiane,
token e carte digitali (da escludere).
"""

from __future__ import annotations

import json
import time
from pathlib import Path

import requests

HEADERS = {"User-Agent": "MTGCompanionPipeline/0.1", "Accept": "application/json"}
SEARCH_URL = "https://api.scryfall.com/cards/search"

# (query, max carte da tenere)
QUERIES: list[tuple[str, int]] = [
    ('!"Delver of Secrets" set:isd', 20),  # transform, multilingua (it incluso)
    ('!"Fire // Ice" set:apc', 20),  # split
    ('!"Bonecrusher Giant" set:eld', 20),  # adventure
    ('!"Valakut Awakening" set:znr', 20),  # modal_dfc
    ("layout:reversible_card", 2),  # reversible (oracle_id solo nelle facce)
    ('!"Lightning Bolt" set:fbb', 10),  # Foreign Black Border: nessuna stampa inglese
    ('!"Sol Ring" (set:c21 or set:cmm or set:ltc)', 20),  # più stampe, prezzi
    ('!"Counterspell" lang:it', 5),  # traduzioni italiane di stampe diverse
    ("t:token set:tmh3", 1),  # token da escludere
    ("is:digital set:ymid", 1),  # digitale da escludere
    ("is:oversized set:ocmd", 1),  # oversized da escludere
]


def fetch(query: str, limit: int) -> list[dict]:
    params = {"q": query, "unique": "prints", "include_multilingual": "true"}
    resp = requests.get(SEARCH_URL, params=params, headers=HEADERS, timeout=30)
    if resp.status_code == 404:  # nessun risultato
        print(f"ATTENZIONE: nessuna carta per '{query}'")
        return []
    resp.raise_for_status()
    return resp.json()["data"][:limit]


def main() -> None:
    cards: list[dict] = []
    seen: set[str] = set()
    for query, limit in QUERIES:
        for card in fetch(query, limit):
            if card["id"] not in seen:
                seen.add(card["id"])
                cards.append(card)
        time.sleep(0.15)  # rate limit Scryfall (max ~10 req/s)
    out = Path(__file__).parent / "fixtures" / "sample_cards.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(cards, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{len(cards)} carte salvate in {out}")


if __name__ == "__main__":
    main()
