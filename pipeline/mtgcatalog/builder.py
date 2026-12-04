"""Costruzione di catalog.db in un'unica passata sullo stream di carte Scryfall (all_cards)."""

from __future__ import annotations

import sqlite3
from pathlib import Path
from typing import Any, Iterable

from . import history as hist
from .constants import PREFERRED_SET_TYPES, SCHEMA_PATH, SCHEMA_VERSION, TRANSLATION_LANGS
from .transform import (
    Card,
    extract_oracle,
    extract_printing,
    extract_translation,
    image_url_matches,
    is_relevant,
    oracle_uuid_of,
    printing_key,
)

MIN_SQLITE = (3, 45, 0)  # trigram con remove_diacritics


class CatalogBuilder:
    """Accumula le carte in memoria (in forma compatta) e poi scrive il database.

    Regola della stampa base (come `default_cards` di Scryfall): per ogni coppia
    (set, collector_number) si tiene la versione inglese; se non esiste si tiene una
    sola versione non inglese, preferendo quella con prezzo, poi l'italiano.
    """

    def __init__(self) -> None:
        self.oracles: dict[str, dict[str, Any]] = {}
        self.printings: list[dict[str, Any]] = []
        self.en_keys: set[tuple[str, str]] = set()
        self.non_en_best: dict[tuple[str, str], tuple[tuple, dict[str, Any]]] = {}
        # lang -> oracle_uuid -> (score, traduzione)
        self.translations: dict[str, dict[str, tuple[tuple, dict[str, Any]]]] = {
            lang: {} for lang in TRANSLATION_LANGS
        }
        self.sets_from_cards: dict[str, dict[str, Any]] = {}
        self.stats = {"seen": 0, "skipped": 0, "image_url_mismatch": 0}

    # ------------------------------------------------------------------ input
    def add(self, card: Card) -> None:
        self.stats["seen"] += 1
        if not is_relevant(card):
            self.stats["skipped"] += 1
            return

        oracle_uuid = oracle_uuid_of(card)
        current = self.oracles.get(oracle_uuid)
        if current is None or current["_priority"] > (1 if card.get("layout") == "reversible_card" else 0):
            self.oracles[oracle_uuid] = extract_oracle(card)

        lang = card.get("lang", "en")
        if lang in self.translations:
            tr = extract_translation(card)
            if tr:
                # Alcune stampe "non inglesi" su Scryfall riportano il testo inglese:
                # si preferiscono quelle con nome/testo davvero tradotti, poi le più recenti.
                english = extract_oracle(card)
                score = (
                    tr["name"].casefold() != card["name"].casefold(),
                    tr["text"] is not None and tr["text"] != english["oracle_text"],
                    card.get("released_at") or "",
                )
                best = self.translations[lang].get(oracle_uuid)
                if best is None or score > best[0]:
                    self.translations[lang][oracle_uuid] = (score, tr)

        key = printing_key(card)
        if lang == "en":
            self.en_keys.add(key)
            self._accept_printing(card)
        elif key not in self.en_keys:
            prices = card.get("prices") or {}
            has_price = prices.get("eur") is not None or prices.get("eur_foil") is not None
            score = (has_price, lang == "it")
            best = self.non_en_best.get(key)
            if best is None or score > best[0]:
                self.non_en_best[key] = (score, extract_printing(card))
                self._remember_set(card)
                if not image_url_matches(card):
                    self.stats["image_url_mismatch"] += 1

    def _accept_printing(self, card: Card) -> None:
        self.printings.append(extract_printing(card))
        self._remember_set(card)
        if not image_url_matches(card):
            self.stats["image_url_mismatch"] += 1

    def _remember_set(self, card: Card) -> None:
        code = card["set"]
        if code not in self.sets_from_cards:
            self.sets_from_cards[code] = {
                "code": code,
                "name": card.get("set_name") or code,
                "set_type": card.get("set_type"),
                "released_at": card.get("released_at"),
                "card_count": None,
                "icon_svg_uri": None,
            }

    def add_all(self, cards: Iterable[Card]) -> None:
        for card in cards:
            self.add(card)

    def final_printings(self) -> list[dict[str, Any]]:
        extra = [p for key, (_, p) in self.non_en_best.items() if key not in self.en_keys]
        return self.printings + extra

    # ----------------------------------------------------------------- output
    def write(
        self,
        db_path: Path,
        *,
        catalog_version: str,
        scryfall_updated_at: str,
        generated_at: str,
        today: int,
        sets_api: list[dict[str, Any]] | None = None,
        history_path: Path | None = None,
    ) -> dict[str, Any]:
        if sqlite3.sqlite_version_info < MIN_SQLITE:
            raise RuntimeError(f"SQLite >= {MIN_SQLITE} richiesto, trovato {sqlite3.sqlite_version}")
        if db_path.exists():
            db_path.unlink()

        printings = self.final_printings()
        used_oracles = {p["oracle_uuid"] for p in printings}
        oracle_list = sorted(
            (o for u, o in self.oracles.items() if u in used_oracles),
            key=lambda o: (o["name"].casefold(), o["oracle_uuid"]),
        )
        oracle_ids = {o["oracle_uuid"]: i for i, o in enumerate(oracle_list, start=1)}
        printings.sort(key=lambda p: (oracle_ids[p["oracle_uuid"]], p["released_at"] or "", p["set_code"], p["collector_number"]))

        conn = sqlite3.connect(db_path)
        conn.execute("PRAGMA journal_mode = OFF")
        conn.execute("PRAGMA synchronous = OFF")
        conn.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))

        with conn:
            self._write_sets(conn, printings, sets_api)
            self._write_oracles(conn, oracle_list)
            self._write_printings(conn, printings, oracle_ids)
            self._write_translations(conn, oracle_ids)
            self._write_derived(conn)
            self._write_fts(conn)

        trends = 0
        since: int | None = None
        if history_path is not None:
            hconn = hist.open_history(history_path)
            try:
                hist.record_day(hconn, today, ((p["scryfall_uuid"], p["price_eur_cents"]) for p in printings))
                hist.prune(hconn, today)
            finally:
                hconn.close()
            trends = hist.compute_trends(conn, history_path, today)
            since = hist.history_since(history_path)

        stats = {
            **self.stats,
            "oracle_cards": len(oracle_list),
            "printings": len(printings),
            "translations_it": conn.execute(
                "SELECT COUNT(*) FROM card_translations WHERE lang = 'it'").fetchone()[0],
            "price_trends": trends,
        }
        meta = {
            "schema_version": str(SCHEMA_VERSION),
            "catalog_version": catalog_version,
            "generated_at": generated_at,
            "scryfall_updated_at": scryfall_updated_at,
            # Inizio dello storico prezzi (YYYY-MM-DD): l'app lo mostra finché lo storico è corto.
            **({"history_since": hist.from_day(since).isoformat()} if since is not None else {}),
            **{f"stat_{k}": str(v) for k, v in stats.items()},
        }
        with conn:
            conn.executemany("INSERT INTO meta(key, value) VALUES (?, ?)", meta.items())
        # Drift (app) confronta user_version con il proprio schemaVersion: se coincidono
        # apre il catalogo senza tentare migrazioni (che fallirebbero in sola lettura).
        conn.execute(f"PRAGMA user_version = {int(SCHEMA_VERSION)}")
        conn.execute("ANALYZE")
        conn.execute("VACUUM")
        conn.close()
        return stats

    def _write_sets(self, conn, printings, sets_api) -> None:
        used = {p["set_code"] for p in printings}
        api = {s["code"]: s for s in sets_api or ()}
        rows = []
        for code in sorted(used):
            base = dict(self.sets_from_cards[code])
            if code in api:
                s = api[code]
                base.update(
                    name=s.get("name") or base["name"],
                    set_type=s.get("set_type") or base["set_type"],
                    released_at=s.get("released_at") or base["released_at"],
                    card_count=s.get("card_count"),
                    icon_svg_uri=s.get("icon_svg_uri"),
                )
            rows.append(base)
        conn.executemany(
            "INSERT INTO sets(code, name, set_type, released_at, card_count, icon_svg_uri) "
            "VALUES (:code, :name, :set_type, :released_at, :card_count, :icon_svg_uri)",
            rows,
        )

    def _write_oracles(self, conn, oracle_list) -> None:
        conn.executemany(
            "INSERT INTO oracle_cards(id, oracle_uuid, name, layout, mana_cost, cmc, type_line, "
            "oracle_text, power, toughness, loyalty, defense, colors, color_identity, keywords, "
            "legal_mask, restricted_mask, edhrec_rank, is_reserved, is_game_changer) VALUES "
            "(:id, :oracle_uuid, :name, :layout, :mana_cost, :cmc, :type_line, :oracle_text, "
            ":power, :toughness, :loyalty, :defense, :colors, :color_identity, :keywords, "
            ":legal_mask, :restricted_mask, :edhrec_rank, :is_reserved, :is_game_changer)",
            ({**o, "id": i} for i, o in enumerate(oracle_list, start=1)),
        )
        conn.executemany(
            "INSERT INTO card_faces(oracle_id, face_index, name, mana_cost, type_line, oracle_text, "
            "power, toughness, loyalty, defense, colors) VALUES (:oracle_id, :face_index, :name, "
            ":mana_cost, :type_line, :oracle_text, :power, :toughness, :loyalty, :defense, :colors)",
            ({**f, "oracle_id": i} for i, o in enumerate(oracle_list, start=1) for f in o["faces"]),
        )

    def _write_printings(self, conn, printings, oracle_ids) -> None:
        conn.executemany(
            "INSERT INTO printings(id, scryfall_uuid, oracle_id, set_code, collector_number, lang, "
            "rarity, released_at, artist, finishes, has_image, has_back_image, is_promo, is_full_art, "
            "is_textless, price_eur_cents, price_eur_foil_cents, cardmarket_id) VALUES "
            "(:id, :scryfall_uuid, :oracle_id, :set_code, :collector_number, :lang, :rarity, "
            ":released_at, :artist, :finishes, :has_image, :has_back_image, :is_promo, :is_full_art, "
            ":is_textless, :price_eur_cents, :price_eur_foil_cents, :cardmarket_id)",
            ({**p, "id": i, "oracle_id": oracle_ids[p["oracle_uuid"]]}
             for i, p in enumerate(printings, start=1)),
        )

    def _write_translations(self, conn, oracle_ids) -> None:
        for lang, by_oracle in self.translations.items():
            items = [(oracle_ids[u], tr) for u, (_, tr) in by_oracle.items() if u in oracle_ids]
            conn.executemany(
                "INSERT INTO card_translations(oracle_id, lang, name, type_line, text) VALUES (?, ?, ?, ?, ?)",
                ((oid, lang, tr["name"], tr["type_line"], tr["text"]) for oid, tr in items),
            )
            conn.executemany(
                "INSERT INTO card_face_translations(oracle_id, lang, face_index, name, type_line, text) "
                "VALUES (?, ?, ?, ?, ?, ?)",
                ((oid, lang, f["face_index"], f["name"], f["type_line"], f["text"])
                 for oid, tr in items for f in tr["faces"]),
            )

    def _write_derived(self, conn) -> None:
        conn.execute(
            "UPDATE oracle_cards SET min_price_eur_cents = ("
            " SELECT MIN(COALESCE(p.price_eur_cents, p.price_eur_foil_cents)) "
            " FROM printings p WHERE p.oracle_id = oracle_cards.id)"
        )
        placeholders = ", ".join("?" for _ in PREFERRED_SET_TYPES)
        conn.execute(
            "UPDATE oracle_cards SET default_printing_id = ("
            " SELECT p.id FROM printings p LEFT JOIN sets s ON s.code = p.set_code"
            " WHERE p.oracle_id = oracle_cards.id"
            " ORDER BY p.has_image DESC, (p.lang = 'en') DESC, p.is_promo ASC,"
            f" (s.set_type IN ({placeholders})) DESC, p.is_full_art ASC,"
            " p.released_at DESC, p.id ASC LIMIT 1)",
            PREFERRED_SET_TYPES,
        )

    def _write_fts(self, conn) -> None:
        conn.execute(
            "INSERT INTO names_fts(rowid, name, name_it) "
            "SELECT o.id, o.name, t.name FROM oracle_cards o "
            "LEFT JOIN card_translations t ON t.oracle_id = o.id AND t.lang = 'it'"
        )
        conn.execute(
            "INSERT INTO text_fts(rowid, type_line, oracle_text, type_line_it, text_it) "
            "SELECT o.id, o.type_line, o.oracle_text, t.type_line, t.text FROM oracle_cards o "
            "LEFT JOIN card_translations t ON t.oracle_id = o.id AND t.lang = 'it'"
        )
        conn.execute("INSERT INTO names_fts(names_fts) VALUES ('optimize')")
        conn.execute("INSERT INTO text_fts(text_fts) VALUES ('optimize')")
