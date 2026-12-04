import gzip
import json
import sqlite3

import pytest

from mtgcatalog import history as hist
from mtgcatalog.builder import CatalogBuilder
from mtgcatalog.constants import FORMAT_BITS, SCHEMA_VERSION
from mtgcatalog.package import package, sha256_of

TODAY = 20_000


@pytest.fixture()
def catalog(cards, tmp_path):
    builder = CatalogBuilder()
    builder.add_all(cards)
    db_path = tmp_path / "catalog.db"
    stats = builder.write(
        db_path,
        catalog_version="20261203000000",
        scryfall_updated_at="2026-12-03T00:00:00+00:00",
        generated_at="2026-12-03T00:10:00+00:00",
        today=TODAY,
        history_path=tmp_path / "history.db",
    )
    conn = sqlite3.connect(db_path)
    yield conn, stats, db_path, tmp_path
    conn.close()


def one(conn, sql, *params):
    row = conn.execute(sql, params).fetchone()
    return row[0] if row and len(row) == 1 else row


def test_meta(catalog):
    conn, *_ = catalog
    assert one(conn, "SELECT value FROM meta WHERE key='schema_version'") == str(SCHEMA_VERSION)
    assert one(conn, "SELECT value FROM meta WHERE key='catalog_version'") == "20261203000000"
    assert one(conn, "PRAGMA user_version") == SCHEMA_VERSION


def test_excluded_cards_absent(catalog):
    conn, stats, *_ = catalog
    assert one(conn, "SELECT COUNT(*) FROM printings WHERE set_code IN ('tmh3','ymid','ocmd')") == 0
    assert stats["skipped"] == 3


def test_english_printing_wins(catalog):
    conn, *_ = catalog
    rows = conn.execute("SELECT lang FROM printings WHERE set_code='isd' AND collector_number='51'").fetchall()
    assert rows == [("en",)]


def test_non_english_only_printing_prefers_priced(catalog):
    conn, *_ = catalog
    rows = conn.execute(
        "SELECT lang, price_eur_cents FROM printings WHERE set_code='fbb' AND collector_number='162'").fetchall()
    assert rows == [("fr", 1603)]
    # Quenya: unica lingua disponibile per quel numero
    assert one(conn, "SELECT lang FROM printings WHERE set_code='ltc' AND collector_number='408'") == "qya"


def test_one_oracle_per_card(catalog):
    conn, *_ = catalog
    assert one(conn, "SELECT COUNT(*) FROM oracle_cards WHERE name='Sol Ring'") == 1
    oid = one(conn, "SELECT id FROM oracle_cards WHERE name='Sol Ring'")
    assert one(conn, "SELECT COUNT(*) FROM printings WHERE oracle_id=?", oid) == 5  # c21, cmm x2, ltc x2


def test_reversible_maps_to_regular_oracle(catalog):
    conn, *_ = catalog
    row = conn.execute(
        "SELECT o.name, o.layout FROM printings p JOIN oracle_cards o ON o.id = p.oracle_id "
        "WHERE p.set_code='sld' AND p.collector_number='1873'").fetchone()
    assert row == ("Aesi, Tyrant of Gyre Strait", "normal")


def test_faces(catalog):
    conn, *_ = catalog
    oid = one(conn, "SELECT id FROM oracle_cards WHERE name LIKE 'Delver of Secrets%'")
    faces = conn.execute("SELECT face_index, name FROM card_faces WHERE oracle_id=? ORDER BY face_index", (oid,)).fetchall()
    assert faces == [(0, "Delver of Secrets"), (1, "Insectile Aberration")]


def test_translations(catalog):
    conn, *_ = catalog
    def it_name(en):
        return one(conn, "SELECT t.name FROM card_translations t JOIN oracle_cards o ON o.id=t.oracle_id "
                         "WHERE o.name=? AND t.lang='it'", en)
    assert it_name("Sol Ring") == "Anello Solare"
    assert it_name("Counterspell") == "Contromagia"
    assert it_name("Lightning Bolt") == "Fulmine"
    assert it_name("Delver of Secrets // Insectile Aberration") == "Scopritore di Segreti // Insetto Aberrante"
    assert one(conn, "SELECT COUNT(*) FROM card_face_translations WHERE lang='it' AND name='Insetto Aberrante'") == 1


def test_translation_prefers_really_translated_printing(cards, tmp_path):
    """Una stampa 'it' più recente ma con testo inglese non deve sostituire la traduzione vera."""
    import copy
    real_it = next(c for c in cards if c["set"] == "isd" and c["lang"] == "it")
    fake_it = copy.deepcopy(real_it)
    fake_it["id"] = "00000000-0000-0000-0000-000000000001"
    fake_it["set"], fake_it["released_at"] = "zzz", "2099-01-01"
    for face in fake_it["card_faces"]:
        face["printed_name"] = face["name"]
        face["printed_type_line"] = face["type_line"]
        face["printed_text"] = face["oracle_text"]

    builder = CatalogBuilder()
    builder.add_all([*cards, fake_it])
    tr = builder.translations["it"][real_it["oracle_id"]][1]
    assert tr["name"] == "Scopritore di Segreti // Insetto Aberrante"


def test_front_cards_excluded():
    from mtgcatalog.transform import is_relevant
    card = {"layout": "front_card", "oracle_id": "x", "games": ["paper"], "name": "Aang", "type_line": "Card"}
    assert not is_relevant(card)


def test_masks_and_filters(catalog):
    conn, *_ = catalog
    # "Al massimo blu": carte con colori sottoinsieme di U
    names = {r[0] for r in conn.execute(
        "SELECT name FROM oracle_cards WHERE colors != 0 AND (colors & ~2) = 0")}
    assert {"Delver of Secrets // Insectile Aberration", "Counterspell"} <= names
    assert "Fire // Ice" not in names
    # Legalità
    modern = FORMAT_BITS["modern"]
    assert one(conn, "SELECT (legal_mask & ?) != 0 FROM oracle_cards WHERE name='Sol Ring'", modern) == 0
    assert one(conn, "SELECT (legal_mask & ?) != 0 FROM oracle_cards WHERE name='Lightning Bolt'", modern) == 1


def test_derived_fields(catalog):
    conn, *_ = catalog
    min_price, default_set = conn.execute(
        "SELECT o.min_price_eur_cents, p.set_code FROM oracle_cards o "
        "JOIN printings p ON p.id = o.default_printing_id WHERE o.name='Sol Ring'").fetchone()
    assert min_price == 103
    assert default_set in ("c21", "cmm", "ltc")
    assert one(conn, "SELECT COUNT(*) FROM oracle_cards WHERE default_printing_id IS NULL") == 0


def fts_names(conn, table, query):
    return {r[0] for r in conn.execute(
        f"SELECT o.name FROM {table} f JOIN oracle_cards o ON o.id = f.rowid WHERE {table} MATCH ?", (query,))}


def test_name_search_substring_and_italian(catalog):
    conn, *_ = catalog
    assert fts_names(conn, "names_fts", '"bolt"') == {"Lightning Bolt"}
    assert fts_names(conn, "names_fts", '"aberrante"') == {"Delver of Secrets // Insectile Aberration"}
    assert fts_names(conn, "names_fts", '"anello sol"') == {"Sol Ring"}
    assert fts_names(conn, "names_fts", '"COUNTERSP"') == {"Counterspell"}


def test_text_search(catalog):
    conn, *_ = catalog
    assert "Delver of Secrets // Insectile Aberration" in fts_names(conn, "text_fts", "type_line_it:mago")
    assert "Counterspell" in fts_names(conn, "text_fts", 'oracle_text:"counter target spell"')


def test_trigram_removes_diacritics():
    conn = sqlite3.connect(":memory:")
    conn.execute("CREATE VIRTUAL TABLE t USING fts5(x, tokenize='trigram remove_diacritics 1')")
    conn.execute("INSERT INTO t VALUES ('Città Perduta')")
    assert conn.execute("SELECT COUNT(*) FROM t WHERE t MATCH '\"citta\"'").fetchone()[0] == 1


def test_trends_and_history(cards, tmp_path):
    history_path = tmp_path / "history.db"
    # Storico finto: Sol Ring cmm 410 (uuid noto) valeva 0,80 € ieri e 0,50 € 7 giorni fa.
    sol_ring = next(c for c in cards if c["set"] == "cmm" and c["collector_number"] == "410" and c["lang"] == "en")
    h = hist.open_history(history_path)
    hist.record_day(h, TODAY - 1, [(sol_ring["id"], 80)])
    hist.record_day(h, TODAY - 8, [(sol_ring["id"], 50)])  # dentro la tolleranza di 2 giorni per 7d
    hist.record_day(h, TODAY - 200, [(sol_ring["id"], 10)])  # da potare
    h.close()

    builder = CatalogBuilder()
    builder.add_all(cards)
    db = tmp_path / "catalog.db"
    stats = builder.write(db, catalog_version="1", scryfall_updated_at="x", generated_at="x",
                          today=TODAY, history_path=history_path)
    conn = sqlite3.connect(db)
    row = conn.execute(
        "SELECT p.price_eur_cents, t.price_1d_cents, t.price_7d_cents, t.price_30d_cents "
        "FROM price_trends t JOIN printings p ON p.id = t.printing_id "
        "WHERE p.scryfall_uuid = ?", (sol_ring["id"],)).fetchone()
    # 30 giorni: storico più corto, si usa il prezzo più vecchio disponibile.
    assert row == (103, 80, 50, 50)
    assert stats["price_trends"] == 1
    since = conn.execute("SELECT value FROM meta WHERE key = 'history_since'").fetchone()[0]
    assert since == hist.from_day(TODAY - 8).isoformat()

    h = sqlite3.connect(history_path)
    days = {r[0] for r in h.execute("SELECT DISTINCT day FROM prices")}
    assert days == {TODAY, TODAY - 1, TODAY - 8}
    # Prezzi sotto 0,10 € non vengono storicizzati
    assert h.execute("SELECT MIN(eur_cents) FROM prices").fetchone()[0] >= 10


def test_package(catalog):
    conn, stats, db_path, tmp_path = catalog
    conn.close()
    manifest = package(db_path, tmp_path / "dist", catalog_version="v", scryfall_updated_at="u",
                       generated_at="g", stats=stats)
    gz = tmp_path / "dist" / "catalog.db.gz"
    assert manifest["sha256"] == sha256_of(gz)
    assert manifest["schema_version"] == SCHEMA_VERSION
    assert gzip.decompress(gz.read_bytes()) == db_path.read_bytes()
    assert json.loads((tmp_path / "dist" / "manifest.json").read_text())["file"] == "catalog.db.gz"
