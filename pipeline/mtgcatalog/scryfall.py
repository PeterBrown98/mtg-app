"""Accesso alle API Scryfall: manifest bulk data, download streaming, elenco set."""

from __future__ import annotations

import gzip
import json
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
    """Scarica in streaming su file.

    I file .gz vengono salvati così come sono (anche se il server dichiarasse
    Content-Encoding gzip); gli altri vengono decompressi dalla codifica di trasporto.
    """
    tmp = dest.with_suffix(dest.suffix + ".part")
    keep_compressed = url.split("?", 1)[0].endswith(".gz")
    with requests.get(url, headers={"User-Agent": USER_AGENT}, stream=True, timeout=120) as resp:
        resp.raise_for_status()
        written = 0
        next_report = 0
        with tmp.open("wb") as f:
            for chunk in resp.raw.stream(chunk_size, decode_content=not keep_compressed):
                f.write(chunk)
                written += len(chunk)
                if written >= next_report:
                    print(f"  scaricati {written / 1e6:,.0f} MB", flush=True)
                    next_report += 250_000_000
    tmp.replace(dest)


def bulk_download(info: dict[str, Any]) -> tuple[str, str, int]:
    """(url, nome file, dimensione) del bulk: preferisce il JSONL compresso, poi il vecchio JSON."""
    url = info.get("jsonl_download_uri") or info.get("download_uri")
    if not url:
        raise RuntimeError(f"Nessun URL di download nel bulk-data: {sorted(info)}")
    size = info.get("compressed_size") or info.get("size") or 0
    return url, url.rsplit("/", 1)[-1], size


def iter_cards(path: Path) -> Iterator[dict[str, Any]]:
    """Itera le carte di un file bulk con memoria costante.

    Formati supportati: JSONL (una carta per riga) e array JSON, entrambi anche gzip.
    """
    opener = gzip.open if path.suffix == ".gz" else open
    if ".jsonl" in path.suffixes:
        with opener(path, "rt", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line:
                    yield json.loads(line)
    else:
        with opener(path, "rb") as f:
            yield from ijson.items(f, "item", use_float=True)
