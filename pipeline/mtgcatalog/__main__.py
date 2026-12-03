"""CLI della pipeline.

    python -m mtgcatalog check --previous-manifest <url|file>
    python -m mtgcatalog build --out dist --history work/history.db [--bulk-file all_cards.json]
"""

from __future__ import annotations

import argparse
import json
import os
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

import requests

from . import history as hist
from . import scryfall
from .builder import CatalogBuilder
from .constants import USER_AGENT
from .package import package


def _set_output(name: str, value: str) -> None:
    """Espone un output allo step successivo di GitHub Actions (se presente)."""
    out = os.environ.get("GITHUB_OUTPUT")
    if out:
        with open(out, "a", encoding="utf-8") as f:
            f.write(f"{name}={value}\n")


def _load_previous_manifest(source: str) -> dict | None:
    try:
        if source.startswith("http"):
            resp = requests.get(source, headers={"User-Agent": USER_AGENT}, timeout=30)
            if resp.status_code == 404:
                return None
            resp.raise_for_status()
            return resp.json()
        path = Path(source)
        return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None
    except (requests.RequestException, ValueError) as exc:
        print(f"Manifest precedente non leggibile ({exc}): procedo con la build")
        return None


def _version_from(updated_at: str) -> str:
    dt = datetime.fromisoformat(updated_at).astimezone(timezone.utc)
    return dt.strftime("%Y%m%d%H%M%S")


def cmd_check(args: argparse.Namespace) -> int:
    info = scryfall.bulk_info()
    previous = _load_previous_manifest(args.previous_manifest)
    changed = previous is None or previous.get("scryfall_updated_at") != info["updated_at"]
    print(f"Scryfall all_cards updated_at: {info['updated_at']}")
    print(f"Ultima build: {previous.get('scryfall_updated_at') if previous else 'nessuna'}")
    print(f"Aggiornamento necessario: {changed}")
    _set_output("changed", str(changed).lower())
    return 0


def cmd_build(args: argparse.Namespace) -> int:
    t0 = time.monotonic()
    work = Path(args.work_dir)
    work.mkdir(parents=True, exist_ok=True)

    if args.bulk_file:
        bulk_path = Path(args.bulk_file)
        updated_at = args.updated_at or datetime.now(timezone.utc).isoformat()
    else:
        info = scryfall.bulk_info()
        updated_at = info["updated_at"]
        url, filename, size = scryfall.bulk_download(info)
        bulk_path = work / filename
        print(f"Download {url} ({size / 1e6:,.0f} MB) ...")
        scryfall.download(url, bulk_path)

    sets_api = None
    if args.sets_file:
        sets_api = json.loads(Path(args.sets_file).read_text(encoding="utf-8"))
    elif not args.offline:
        sets_api = scryfall.fetch_sets()

    print(f"Elaborazione {bulk_path} ...")
    builder = CatalogBuilder()
    for n, card in enumerate(scryfall.iter_cards(bulk_path), start=1):
        builder.add(card)
        if n % 100_000 == 0:
            print(f"  {n:,} carte lette ({time.monotonic() - t0:,.0f}s)", flush=True)

    updated_dt = datetime.fromisoformat(updated_at).astimezone(timezone.utc)
    catalog_version = _version_from(updated_at)
    generated_at = datetime.now(timezone.utc).isoformat(timespec="seconds")
    db_path = work / "catalog.db"
    print("Scrittura catalog.db ...")
    stats = builder.write(
        db_path,
        catalog_version=catalog_version,
        scryfall_updated_at=updated_at,
        generated_at=generated_at,
        today=hist.to_day(updated_dt.date()),
        sets_api=sets_api,
        history_path=Path(args.history) if args.history else None,
    )
    manifest = package(
        db_path,
        Path(args.out),
        catalog_version=catalog_version,
        scryfall_updated_at=updated_at,
        generated_at=generated_at,
        stats=stats,
    )
    print(json.dumps(manifest, indent=2))
    if stats["image_url_mismatch"]:
        print(f"ATTENZIONE: {stats['image_url_mismatch']} URL immagine non seguono la regola deterministica")
    print(f"Completato in {time.monotonic() - t0:,.0f}s")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="mtgcatalog")
    sub = parser.add_subparsers(dest="command", required=True)

    p_check = sub.add_parser("check", help="Verifica se Scryfall ha dati più recenti dell'ultima build")
    p_check.add_argument("--previous-manifest", required=True, help="URL o file del manifest pubblicato")
    p_check.set_defaults(func=cmd_check)

    p_build = sub.add_parser("build", help="Costruisce catalog.db.gz e manifest.json")
    p_build.add_argument("--out", default="dist")
    p_build.add_argument("--work-dir", default="work")
    p_build.add_argument("--history", help="Percorso di history.db (creato se assente)")
    p_build.add_argument("--bulk-file", help="File all_cards locale (salta il download)")
    p_build.add_argument("--updated-at", help="updated_at da usare con --bulk-file (ISO 8601)")
    p_build.add_argument("--sets-file", help="JSON locale con l'elenco dei set")
    p_build.add_argument("--offline", action="store_true", help="Non contattare le API Scryfall per i set")
    p_build.set_defaults(func=cmd_build)

    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
