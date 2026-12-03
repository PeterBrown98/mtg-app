"""Accesso alle API Scryfall: manifest bulk data, download streaming, elenco set."""

from __future__ import annotations

import time
from pathlib import Path
from typing import Any, Iterator

import ijson
import requests

from .constants import USER_AGENT

API = "https://api.scryfall.com"
HEADERS = {"User-Agent": USER_AGENT, "Accept": "application/json"}


def _get_json(url: str) -> Any:
    resp = requests.get(url, headers=HEADERS, timeout=60)
    resp.raise_for_status()
    time.sleep(0.1)  # rispetto del rate limit
    return resp.json()


def bulk_info(bulk_type: str = "all_cards") -> dict[str, Any]:
    """Ritorna l'oggetto bulk-data (download_uri, updated_at, size, ...)."""
    return _get_json(f"{API}/bulk-data/{bulk_type.replace('_', '-')}")


def fetch_sets() -> list[dict[str, Any]]:
    sets: list[dict[str, Any]] = []
    url: str | None = f"{API}/sets"
    while url:
        page = _get_json(url)
        sets.extend(page["data"])
        url = page.get("next_page") if page.get("has_more") else None
    return sets


def download(url: str, dest: Path, chunk_size: int = 1 << 20) -> None:
    """Scarica in streaming su file (decompressione gzip di trasporto automatica)."""
    tmp = dest.with_suffix(dest.suffix + ".part")
    with requests.get(url, headers={"User-Agent": USER_AGENT}, stream=True, timeout=120) as resp:
        resp.raise_for_status()
        written = 0
        next_report = 0
        with tmp.open("wb") as f:
            for chunk in resp.iter_content(chunk_size=chunk_size):
                f.write(chunk)
                written += len(chunk)
                if written >= next_report:
                    print(f"  scaricati {written / 1e6:,.0f} MB", flush=True)
                    next_report += 250_000_000
    tmp.replace(dest)


def iter_cards(path: Path) -> Iterator[dict[str, Any]]:
    """Itera le carte di un file bulk (array JSON) con memoria costante."""
    with path.open("rb") as f:
        yield from ijson.items(f, "item", use_float=True)
