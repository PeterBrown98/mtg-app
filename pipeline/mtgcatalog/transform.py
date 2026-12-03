"""Funzioni pure che trasformano un oggetto carta Scryfall nelle righe del catalogo."""

from __future__ import annotations

import json
from decimal import Decimal, InvalidOperation
from typing import Any

from .constants import COLOR_BITS, EXCLUDED_LAYOUTS, FINISH_BITS, FORMAT_BITS

Card = dict[str, Any]

FACE_SEPARATOR = " // "
TEXT_FACE_SEPARATOR = "\n//\n"


def color_mask(colors: list[str] | None) -> int:
    mask = 0
    for c in colors or ():
        mask |= COLOR_BITS.get(c, 0)
    return mask


def legality_masks(legalities: dict[str, str] | None) -> tuple[int, int]:
    """Ritorna (legal_mask, restricted_mask). Le carte ristrette contano come legali."""
    legal = restricted = 0
    for fmt, status in (legalities or {}).items():
        bit = FORMAT_BITS.get(fmt)
        if bit is None:
            continue
        if status in ("legal", "restricted"):
            legal |= bit
        if status == "restricted":
            restricted |= bit
    return legal, restricted


def finish_mask(finishes: list[str] | None) -> int:
    mask = 0
    for f in finishes or ():
        mask |= FINISH_BITS.get(f, 0)
    return mask


def price_to_cents(value: Any) -> int | None:
    if value in (None, ""):
        return None
    try:
        return int((Decimal(str(value)) * 100).to_integral_value())
    except InvalidOperation:
        return None


def image_url(scryfall_uuid: str, size: str = "normal", face: str = "front") -> str:
    """URL deterministico delle immagini Scryfall (stessa regola usata dall'app)."""
    u = scryfall_uuid
    return f"https://cards.scryfall.io/{size}/{face}/{u[0]}/{u[1]}/{u}.jpg"


def image_url_matches(card: Card) -> bool:
    """Verifica che l'URL fornito da Scryfall segua la regola deterministica."""
    uris = card.get("image_uris")
    if not uris and card.get("card_faces"):
        uris = card["card_faces"][0].get("image_uris")
    if not uris or "normal" not in uris:
        return True  # niente immagine: nulla da verificare
    return uris["normal"].split("?", 1)[0] == image_url(card["id"])


def is_relevant(card: Card) -> bool:
    """Solo carte cartacee giocabili: niente token, digitali, oversized."""
    if card.get("digital") or card.get("oversized"):
        return False
    if card.get("layout") in EXCLUDED_LAYOUTS:
        return False
    games = card.get("games")
    if games is not None and "paper" not in games:
        return False
    return oracle_uuid_of(card) is not None


def _is_reversible(card: Card) -> bool:
    return card.get("layout") == "reversible_card"


def oracle_uuid_of(card: Card) -> str | None:
    if card.get("oracle_id"):
        return card["oracle_id"]
    faces = card.get("card_faces") or []
    return faces[0].get("oracle_id") if faces else None


def printing_key(card: Card) -> tuple[str, str]:
    return card["set"], card["collector_number"]


def extract_oracle(card: Card) -> dict[str, Any]:
    """Dati della carta logica. Per le reversible si usa la prima faccia (è la stessa carta)."""
    faces = card.get("card_faces") or []
    if _is_reversible(card) and faces:
        src = {**card, **faces[0]}
        faces = []
    else:
        src = card

    mana_cost = src.get("mana_cost")
    oracle_text = src.get("oracle_text")
    colors = src.get("colors")
    if faces:
        if mana_cost is None:
            mana_cost = FACE_SEPARATOR.join(f["mana_cost"] for f in faces if f.get("mana_cost")) or None
        if oracle_text is None:
            oracle_text = TEXT_FACE_SEPARATOR.join(f.get("oracle_text", "") for f in faces)
        if colors is None:
            colors = sorted({c for f in faces for c in f.get("colors") or ()})

    first = faces[0] if faces else {}
    legal, restricted = legality_masks(card.get("legalities"))
    keywords = card.get("keywords")
    return {
        "oracle_uuid": oracle_uuid_of(card),
        "name": src["name"],
        "layout": src.get("layout") or card["layout"],
        "mana_cost": mana_cost,
        "cmc": float(src.get("cmc") or 0),
        "type_line": src.get("type_line") or "",
        "oracle_text": oracle_text,
        "power": src.get("power", first.get("power")),
        "toughness": src.get("toughness", first.get("toughness")),
        "loyalty": src.get("loyalty", first.get("loyalty")),
        "defense": src.get("defense", first.get("defense")),
        "colors": color_mask(colors),
        "color_identity": color_mask(card.get("color_identity")),
        "keywords": json.dumps(keywords, ensure_ascii=False) if keywords else None,
        "legal_mask": legal,
        "restricted_mask": restricted,
        "edhrec_rank": card.get("edhrec_rank"),
        "is_reserved": int(bool(card.get("reserved"))),
        "is_game_changer": int(bool(card.get("game_changer"))),
        "faces": [
            {
                "face_index": i,
                "name": f["name"],
                "mana_cost": f.get("mana_cost") or None,
                "type_line": f.get("type_line"),
                "oracle_text": f.get("oracle_text"),
                "power": f.get("power"),
                "toughness": f.get("toughness"),
                "loyalty": f.get("loyalty"),
                "defense": f.get("defense"),
                "colors": color_mask(f.get("colors")),
            }
            for i, f in enumerate(faces)
        ],
        # Priorità della fonte: una stampa non-reversible è più rappresentativa.
        "_priority": 1 if _is_reversible(card) else 0,
    }


def extract_printing(card: Card) -> dict[str, Any]:
    faces = card.get("card_faces") or []
    prices = card.get("prices") or {}
    artist = card.get("artist") or (faces[0].get("artist") if faces else None)
    return {
        "scryfall_uuid": card["id"],
        "oracle_uuid": oracle_uuid_of(card),
        "set_code": card["set"],
        "collector_number": card["collector_number"],
        "lang": card.get("lang", "en"),
        "rarity": card.get("rarity"),
        "released_at": card.get("released_at"),
        "artist": artist,
        "finishes": finish_mask(card.get("finishes")),
        "has_image": int(card.get("image_status") != "missing"),
        "has_back_image": int(bool(faces) and "image_uris" not in card
                              and len(faces) > 1 and "image_uris" in faces[1]),
        "is_promo": int(bool(card.get("promo"))),
        "is_full_art": int(bool(card.get("full_art"))),
        "is_textless": int(bool(card.get("textless"))),
        "price_eur_cents": price_to_cents(prices.get("eur")),
        "price_eur_foil_cents": price_to_cents(prices.get("eur_foil")),
        "cardmarket_id": card.get("cardmarket_id"),
    }


def _clean(value: Any) -> str | None:
    if value is None:
        return None
    value = str(value).strip()
    return value or None


def extract_translation(card: Card) -> dict[str, Any] | None:
    """Testo stampato (printed_*) di una stampa non inglese, o None se assente."""
    faces = card.get("card_faces") or []
    if _is_reversible(card):
        faces = faces[:1]
    if faces and not _clean(card.get("printed_name")):
        face_rows = []
        for i, f in enumerate(faces):
            name = _clean(f.get("printed_name"))
            if not name:
                return None
            face_rows.append({
                "face_index": i,
                "name": name,
                "type_line": _clean(f.get("printed_type_line")),
                "text": _clean(f.get("printed_text")),
            })
        if len(face_rows) == 1:  # reversible: stessa carta su entrambe le facce
            row = face_rows[0]
            return {"name": row["name"], "type_line": row["type_line"], "text": row["text"], "faces": []}
        texts = [r["text"] for r in face_rows]
        types = [r["type_line"] for r in face_rows]
        return {
            "name": FACE_SEPARATOR.join(r["name"] for r in face_rows),
            "type_line": FACE_SEPARATOR.join(t for t in types if t) or None,
            "text": TEXT_FACE_SEPARATOR.join(t or "" for t in texts) if any(texts) else None,
            "faces": face_rows,
        }
    name = _clean(card.get("printed_name"))
    if not name:
        return None
    return {
        "name": name,
        "type_line": _clean(card.get("printed_type_line")),
        "text": _clean(card.get("printed_text")),
        "faces": [],
    }
