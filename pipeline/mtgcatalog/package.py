"""Compressione del catalogo e generazione di manifest.json."""

from __future__ import annotations

import gzip
import hashlib
import json
import shutil
from pathlib import Path
from typing import Any

from .constants import SCHEMA_VERSION


def sha256_of(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def package(
    db_path: Path,
    out_dir: Path,
    *,
    catalog_version: str,
    scryfall_updated_at: str,
    generated_at: str,
    stats: dict[str, Any],
) -> dict[str, Any]:
    out_dir.mkdir(parents=True, exist_ok=True)
    gz_path = out_dir / "catalog.db.gz"
    with db_path.open("rb") as src, gzip.open(gz_path, "wb", compresslevel=9) as dst:
        shutil.copyfileobj(src, dst, length=1 << 20)

    manifest = {
        "schema_version": SCHEMA_VERSION,
        "catalog_version": catalog_version,
        "generated_at": generated_at,
        "scryfall_updated_at": scryfall_updated_at,
        "file": gz_path.name,
        "size_bytes": gz_path.stat().st_size,
        "uncompressed_size_bytes": db_path.stat().st_size,
        "sha256": sha256_of(gz_path),
        "stats": stats,
    }
    (out_dir / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    return manifest
