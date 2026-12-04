"""Storico prezzi giornaliero (history.db) e calcolo della tabella price_trends del catalogo.

history.db è persistito tra un'esecuzione e l'altra della pipeline (asset di una release
GitHub). Le chiavi sono gli UUID Scryfall perché gli ID interi del catalogo cambiano ad
ogni build.
"""

from __future__ import annotations

import sqlite3
from datetime import date
from pathlib import Path
from typing import Iterable

from .constants import HISTORY_KEEP_DAYS, HISTORY_MIN_PRICE_CENTS, TREND_WINDOWS

HISTORY_SCHEMA = """
CREATE TABLE IF NOT EXISTS keys (
    id   INTEGER PRIMARY KEY,
    uuid TEXT NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS prices (
    key_id    INTEGER NOT NULL,
    day       INTEGER NOT NULL,   -- giorni dal 1970-01-01
    eur_cents INTEGER NOT NULL,
    PRIMARY KEY (key_id, day)
) WITHOUT ROWID;
CREATE INDEX IF NOT EXISTS idx_prices_day ON prices(day);
"""

_EPOCH = date(1970, 1, 1)


def to_day(d: date) -> int:
    return (d - _EPOCH).days


def from_day(day: int) -> date:
    return date.fromordinal(_EPOCH.toordinal() + day)


def open_history(path: Path) -> sqlite3.Connection:
    conn = sqlite3.connect(path)
    conn.executescript(HISTORY_SCHEMA)
    return conn


def record_day(conn: sqlite3.Connection, day: int, prices: Iterable[tuple[str, int | None]]) -> int:
    """Registra i prezzi del giorno (sovrascrive se il giorno è già presente). Ritorna le righe scritte."""
    rows = [(uuid, cents) for uuid, cents in prices
            if cents is not None and cents >= HISTORY_MIN_PRICE_CENTS]
    with conn:
        conn.execute("DELETE FROM prices WHERE day = ?", (day,))
        conn.executemany("INSERT OR IGNORE INTO keys(uuid) VALUES (?)", ((u,) for u, _ in rows))
        conn.executemany(
            "INSERT INTO prices(key_id, day, eur_cents) "
            "SELECT id, ?, ? FROM keys WHERE uuid = ?",
            ((day, cents, uuid) for uuid, cents in rows),
        )
    return len(rows)


def prune(conn: sqlite3.Connection, today: int, keep_days: int = HISTORY_KEEP_DAYS) -> None:
    with conn:
        conn.execute("DELETE FROM prices WHERE day < ?", (today - keep_days,))
        conn.execute("DELETE FROM keys WHERE id NOT IN (SELECT DISTINCT key_id FROM prices)")


def history_since(history_path: Path) -> int | None:
    """Primo giorno presente nello storico."""
    conn = sqlite3.connect(history_path)
    try:
        return conn.execute("SELECT MIN(day) FROM prices").fetchone()[0]
    finally:
        conn.close()


def compute_trends(catalog: sqlite3.Connection, history_path: Path, today: int) -> int:
    """Popola price_trends del catalogo leggendo history.db. Ritorna il numero di righe."""
    catalog.execute("ATTACH DATABASE ? AS h", (str(history_path),))
    try:
        subqueries = []
        params: list[int] = []
        for _col, days_ago, tolerance in TREND_WINDOWS:
            target = today - days_ago
            # Prezzo di N giorni fa (con tolleranza); se lo storico è più corto della finestra,
            # il prezzo più vecchio disponibile: i trend si vedono da subito, su un periodo più breve.
            subqueries.append(
                "COALESCE("
                "(SELECT hp.eur_cents FROM h.prices hp WHERE hp.key_id = k.id "
                "AND hp.day BETWEEN ? AND ? ORDER BY hp.day DESC LIMIT 1), "
                "(SELECT hp.eur_cents FROM h.prices hp WHERE hp.key_id = k.id "
                "AND hp.day > ? AND hp.day < ? ORDER BY hp.day ASC LIMIT 1))"
            )
            params += [target - tolerance, target, target, today]
        cols = ", ".join(col for col, _, _ in TREND_WINDOWS)
        with catalog:
            catalog.execute(
                f"INSERT INTO price_trends(printing_id, {cols}) "
                f"SELECT p.id, {', '.join(subqueries)} "
                "FROM printings p JOIN h.keys k ON k.uuid = p.scryfall_uuid "
                "WHERE p.price_eur_cents >= ?",
                (*params, HISTORY_MIN_PRICE_CENTS),
            )
            all_null = " AND ".join(f"{col} IS NULL" for col, _, _ in TREND_WINDOWS)
            catalog.execute(f"DELETE FROM price_trends WHERE {all_null}")
        return catalog.execute("SELECT COUNT(*) FROM price_trends").fetchone()[0]
    finally:
        catalog.execute("DETACH DATABASE h")
