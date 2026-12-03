import pytest

from mtgcatalog.constants import FORMAT_BITS
from mtgcatalog.transform import (
    color_mask,
    extract_oracle,
    extract_printing,
    extract_translation,
    image_url_matches,
    is_relevant,
    legality_masks,
    price_to_cents,
)


def pick(cards, *, set_code, lang="en", cn=None, layout=None):
    for c in cards:
        if c["set"] == set_code and c["lang"] == lang and (cn is None or c["collector_number"] == cn) \
                and (layout is None or c["layout"] == layout):
            return c
    raise LookupError(set_code)


def test_color_mask():
    assert color_mask(None) == 0
    assert color_mask([]) == 0
    assert color_mask(["W", "U"]) == 3
    assert color_mask(["W", "U", "B", "R", "G"]) == 31


def test_legality_masks_counts_restricted_as_legal():
    legal, restricted = legality_masks({"vintage": "restricted", "modern": "legal",
                                        "legacy": "banned", "nonexistent": "legal"})
    assert legal == FORMAT_BITS["vintage"] | FORMAT_BITS["modern"]
    assert restricted == FORMAT_BITS["vintage"]


@pytest.mark.parametrize("value,expected", [
    (None, None), ("", None), ("0.58", 58), ("2115.02", 211502), ("1", 100), ("0.005", 0), ("abc", None),
])
def test_price_to_cents(value, expected):
    assert price_to_cents(value) == expected


def test_relevance_filters(cards):
    token = pick(cards, set_code="tmh3")
    digital = pick(cards, set_code="ymid")
    oversized = pick(cards, set_code="ocmd")
    assert not is_relevant(token)
    assert not is_relevant(digital)
    assert not is_relevant(oversized)
    assert is_relevant(pick(cards, set_code="isd"))


def test_transform_card_oracle(cards):
    o = extract_oracle(pick(cards, set_code="isd"))
    assert o["name"] == "Delver of Secrets // Insectile Aberration"
    assert o["mana_cost"] == "{U}"
    assert o["colors"] == 2
    assert o["power"] == "1"
    assert [f["name"] for f in o["faces"]] == ["Delver of Secrets", "Insectile Aberration"]
    assert "Flying" in o["oracle_text"]


def test_split_card_oracle(cards):
    o = extract_oracle(pick(cards, set_code="apc"))
    assert o["mana_cost"] == "{1}{R} // {1}{U}"
    assert o["colors"] == 2 | 8
    assert "\n//\n" in o["oracle_text"]


def test_reversible_card_uses_first_face(cards):
    card = next(c for c in cards if c["layout"] == "reversible_card")
    o = extract_oracle(card)
    assert o["oracle_uuid"] == card["card_faces"][0]["oracle_id"]
    assert " // " not in o["name"]
    assert o["faces"] == []
    assert o["_priority"] == 1
    p = extract_printing(card)
    assert p["has_back_image"] == 1


def test_printing_fields(cards):
    p = extract_printing(pick(cards, set_code="znr", cn="174"))
    assert p["price_eur_cents"] is not None
    assert p["finishes"] == 3
    assert p["has_back_image"] == 1
    assert p["cardmarket_id"] == 494569
    single = extract_printing(pick(cards, set_code="cmm", cn="410"))
    assert single["has_back_image"] == 0


def test_translation_dfc(cards):
    tr = extract_translation(pick(cards, set_code="isd", lang="it"))
    assert tr["name"] == "Scopritore di Segreti // Insetto Aberrante"
    assert [f["name"] for f in tr["faces"]] == ["Scopritore di Segreti", "Insetto Aberrante"]
    assert tr["faces"][1]["text"] == "Volare"


def test_translation_single_face(cards):
    tr = extract_translation(pick(cards, set_code="ltc", lang="it"))
    assert tr["name"] == "Anello Solare"
    assert tr["faces"] == []


def test_translation_missing_for_english(cards):
    assert extract_translation(pick(cards, set_code="cmm", cn="410")) is None


def test_image_urls_are_deterministic(cards):
    assert all(image_url_matches(c) for c in cards)
