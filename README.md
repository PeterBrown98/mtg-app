# MTG Companion

App mobile (Flutter) per giocatori di Magic: The Gathering: ricerca carte offline, collezione, deckbuilder, trend prezzi, segnapunti e accesso rapido ai siti MTG. Gratuita, local-first, senza account.

- Specifica completa: [SpecificaTecnica.md](SpecificaTecnica.md)
- Data pipeline del catalogo: [pipeline/README.md](pipeline/README.md)

## Sviluppo

```powershell
flutter pub get
dart run build_runner build      # codice generato Drift/Riverpod (già incluso nel repository)
flutter gen-l10n                 # traduzioni (lib/core/l10n/*.arb)
flutter analyze
flutter test
flutter run
```

Le fixture in `test/fixtures/` sono generate dalla pipeline a partire da `pipeline/tests/fixtures/sample_cards.json`.

---
MTG Companion è Fan Content non ufficiale, consentito dalla Fan Content Policy. Non approvato né sponsorizzato da Wizards of the Coast. Dati e immagini delle carte forniti da [Scryfall](https://scryfall.com).
