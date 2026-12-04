/// Interpretazione del testo letto dall'OCR su una carta Magic.
///
/// Carte con frame moderno (dal 2014 circa) riportano in basso a sinistra il numero di
/// collezione e il codice del set con la lingua, ad esempio:
///   "0410" / "R 0410" / "123/274 R"   e   "CMM • EN" / "M20 · IT"
/// Per le carte più vecchie resta solo il nome in alto.
library;

class ScanCandidate {
  const ScanCandidate({this.setCode, this.collectorNumber, this.title});

  final String? setCode;
  final String? collectorNumber;

  /// Riga più probabile per il nome della carta (la prima riga "testuale" in alto).
  final String? title;

  bool get hasSetNumber => setCode != null && collectorNumber != null;
}

const _languages = 'EN|IT|DE|FR|ES|SP|PT|JP|JA|KO|KR|RU|CS|CT|ZH|PH';

/// Codice set seguito dalla lingua, separati da un punto (• · . * -) o da spazi.
final _setLine = RegExp('\\b([A-Z0-9]{3,5})\\s*[•·.*\\-–]?\\s*($_languages)\\b');

/// Numero di collezione: "0410", "123/274", eventualmente con lettera di rarità vicina.
final _numberToken = RegExp(r'(?<![\d/])(\d{1,4})(?:\s*/\s*\d{1,4})?(?![\d/])');

/// Parole che compaiono nella riga del tipo e non sono nomi di carta.
final _notTitle = RegExp(r'^(creature|creatura|instant|istantaneo|sorcery|stregoneria|artifact|artefatto|'
    r'enchantment|incantesimo|land|terra|legendary|leggendari)', caseSensitive: false);

/// [lines] = righe nell'ordine di lettura (dall'alto in basso), come restituite dall'OCR.
ScanCandidate parseScanText(List<String> lines) {
  final cleaned = [for (final l in lines) l.trim()].where((l) => l.isNotEmpty).toList();

  String? setCode;
  String? number;
  for (var i = 0; i < cleaned.length; i++) {
    final m = _setLine.firstMatch(cleaned[i].toUpperCase());
    if (m == null) continue;
    final code = m.group(1)!;
    // Esclude falsi positivi tutti numerici (es. "2024 EN").
    if (RegExp(r'^\d+$').hasMatch(code)) continue;
    setCode = code.toLowerCase();
    // Il numero è di solito sulla stessa riga o su quella immediatamente sopra/sotto.
    for (final j in [i - 1, i, i + 1]) {
      if (j < 0 || j >= cleaned.length) continue;
      final text = j == i ? cleaned[j].toUpperCase().replaceFirst(m.group(0)!, ' ') : cleaned[j];
      final n = _numberToken.firstMatch(text);
      if (n != null) {
        number = int.parse(n.group(1)!).toString(); // senza zeri iniziali
        break;
      }
    }
    break;
  }

  String? title;
  for (final l in cleaned.take(4)) {
    final letters = l.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ]'), '');
    if (letters.length >= 3 && !_notTitle.hasMatch(l) && !RegExp(r'^\d').hasMatch(l)) {
      // Rimuove l'eventuale costo di mana letto come cifre/simboli in fondo alla riga.
      title = l.replaceAll(RegExp(r'[\s\d{}()®©™]+$'), '').trim();
      break;
    }
  }

  return ScanCandidate(setCode: setCode, collectorNumber: number, title: title);
}
