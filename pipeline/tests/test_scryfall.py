import gzip
import json

import pytest

from mtgcatalog.scryfall import bulk_download, iter_cards


def test_bulk_download_prefers_jsonl():
    info = {"jsonl_download_uri": "https://x/all-cards-1.jsonl.gz", "compressed_size": 10,
            "download_uri": "https://x/all-cards-1.json", "size": 99}
    assert bulk_download(info) == ("https://x/all-cards-1.jsonl.gz", "all-cards-1.jsonl.gz", 10)


def test_bulk_download_legacy_json():
    info = {"download_uri": "https://x/all-cards-1.json", "size": 99}
    assert bulk_download(info) == ("https://x/all-cards-1.json", "all-cards-1.json", 99)


def test_bulk_download_missing_url():
    with pytest.raises(RuntimeError):
        bulk_download({"updated_at": "x"})


@pytest.mark.parametrize("name", ["cards.jsonl.gz", "cards.jsonl", "cards.json", "cards.json.gz"])
def test_iter_cards_formats(cards, tmp_path, name):
    sample = cards[:5]
    path = tmp_path / name
    if ".jsonl" in name:
        payload = "\n".join(json.dumps(c) for c in sample) + "\n\n"
    else:
        payload = json.dumps(sample)
    data = payload.encode("utf-8")
    path.write_bytes(gzip.compress(data) if name.endswith(".gz") else data)
    assert [c["id"] for c in iter_cards(path)] == [c["id"] for c in sample]
