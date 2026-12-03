# Data Pipeline — catalog.db

Costruisce `catalog.db` (schema in [schema.sql](schema.sql)) dai bulk data `all_cards` di Scryfall e lo pubblica come release GitHub. Gira ogni 6 ore tramite [.github/workflows/build_catalog.yml](../.github/workflows/build_catalog.yml); la build vera parte solo quando Scryfall ha dati nuovi (circa una volta al giorno).

## Output pubblicati (repository pubblico)
| Release | File | Uso |
|---|---|---|
| `catalog` | `manifest.json` | Letto dall'app all'avvio (versione, sha256, dimensione) |
| `catalog` | `catalog.db.gz` | Catalogo completo, sostituito per intero dall'app |
| `history` | `history.db.gz` | Storico prezzi (90 giorni), usato solo dalla pipeline |

URL per l'app: `https://github.com/<utente>/<repo>/releases/download/catalog/manifest.json`

## Uso locale
```powershell
cd pipeline
py -3.12 -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python -m pytest -q                       # test sulle carte campione
.venv\Scripts\python -m mtgcatalog build --history work\history.db   # build completa (scarica ~2 GB)
```
Opzioni utili di `build`: `--bulk-file` per riusare un file già scaricato, `--offline` per non chiamare le API dei set.

La fixture dei test (`tests/fixtures/sample_cards.json`) si rigenera con `python tests/fetch_fixtures.py`.

## Regole principali
- Una stampa per (set, numero): l'inglese se esiste, altrimenti una sola lingua (prima quella con prezzo, poi l'italiano).
- Escluse: token, emblemi, art series, carte digitali, oversized.
- Traduzioni italiane per carta logica, dalla stampa italiana più recente con testo.
- Storico: solo prezzi non-foil ≥ 0,10 €, finestra di 90 giorni; `price_trends` contiene il prezzo di 1/7/30 giorni fa.
