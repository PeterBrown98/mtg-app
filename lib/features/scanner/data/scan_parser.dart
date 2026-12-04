/// Interpretazione del testo letto dall'OCR su una carta Magic.
///
/// Carte con frame moderno (dal 2014 circa) riportano in basso a sinistra il numero di
/// collezione e il codice del set con la lingua, ad esempio:
///   "0410" / "R 0410" / "123/274 R"   e   "CMM • EN" / "M20 · IT"
/// Per le carte più vecchie resta solo il nome in alto.
library;

class ScanCandidate {
  const ScanCandidate({this.pairs = const [], this.title});

  /// Coppie (codice set, numero) plausibili, dalla più probabile. Comprendono le varianti
  /// per gli errori tipici dell'OCR (0/O, 1/I, 5/S, 8/B nel codice del set).
  final List<(String, String)> pairs;

  /// Riga più probabile per il nome della carta (la prima riga "testuale" in alto).
  final String? title;

  String? get setCode => pairs.firstOrNull?.$1;
  String? get collectorNumber => pairs.firstOrNull?.$2;
  bool get hasSetNumber => pairs.isNotEmpty;
  bool get isEmpty => pairs.isEmpty && title == null;
}

const _languages = 'EN|IT|DE|FR|ES|SP|PT|JP|JA|KO|KR|RU|CS|CT|ZH|PH';

/// Codice set seguito dalla lingua, separati da un punto (• · . * - +) o da spazi.
final _setLine = RegExp('\\b([A-Z0-9]{3,5})\\s*[•·.*+\\-–]?\\s*($_languages)\\b');

/// Numero di collezione: "0410", "123/274", eventualmente con lettera di rarità vicina.
final _numberToken = RegExp(r'(?<![\d/])(\d{1,4})(?:\s*/\s*\d{1,4})?(?![\d/])');

/// Parole che compaiono nella riga del tipo e non sono nomi di carta.
final _notTitle = RegExp(r'^(creature|creatura|instant|istantaneo|sorcery|stregoneria|artifact|artefatto|'
    r'enchantment|incantesimo|land|terra|legendary|leggendari)', caseSensitive: false);

/// Lettere che l'OCR scambia con cifre nei numeri (es. "O41O" → "0410").
String _digitsFix(String text) => text.replaceAllMapped(
      RegExp(r'(?<=[\d/])[OoQD]|[OoQD](?=[\d/])|(?<=\d)[Il|]|[Il|](?=\d)'),
      (m) => switch (m.group(0)!) { 'I' || 'l' || '|' => '1', _ => '0' },
    );

const _swaps = {'0': 'O', 'O': '0', '1': 'I', 'I': '1', '5': 'S', 'S': '5', '8': 'B', 'B': '8'};

/// Il codice letto più le varianti con le confusioni tipiche dell'OCR (al massimo 16).
List<String> _codeVariants(String code) {
  var variants = [''];
  for (final ch in code.split('')) {
    final alt = _swaps[ch];
    variants = [
      for (final v in variants) ...[v + ch, if (alt != null) v + alt],
    ];
    if (variants.length > 16) variants = variants.sublist(0, 16);
  }
  return variants;
}

/// [lines] = righe nell'ordine di lettura (dall'alto in basso), come restituite dall'OCR.
ScanCandidate parseScanText(List<String> lines) {
  final cleaned = [for (final l in lines) l.trim()].where((l) => l.isNotEmpty).toList();

  final pairs = <(String, String)>[];
  for (var i = 0; i < cleaned.length; i++) {
    for (final m in _setLine.allMatches(cleaned[i].toUpperCase())) {
      final code = m.group(1)!;
      // Esclude falsi positivi tutti numerici (es. "2024 EN").
      if (RegExp(r'^\d+$').hasMatch(code)) continue;
      // Il numero è di solito sulla stessa riga o su quella immediatamente sopra/sotto.
      String? number;
      for (final j in [i - 1, i, i + 1]) {
        if (j < 0 || j >= cleaned.length) continue;
        final raw = j == i ? cleaned[j].toUpperCase().replaceFirst(m.group(0)!, ' ') : cleaned[j];
        final n = _numberToken.firstMatch(_digitsFix(raw));
        if (n != null) {
          number = int.parse(n.group(1)!).toString(); // senza zeri iniziali
          break;
        }
      }
      if (number == null) continue;
      for (final v in _codeVariants(code)) {
        final pair = (v.toLowerCase(), number);
        if (!pairs.contains(pair)) pairs.add(pair);
      }
    }
  }

  String? title;
  for (final l in cleaned.take(5)) {
    final letters = l.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ]'), '');
    if (letters.length >= 3 && !_notTitle.hasMatch(l) && !RegExp(r'^\d').hasMatch(l)) {
      // Rimuove l'eventuale costo di mana letto come cifre/simboli in fondo alla riga.
      title = l.replaceAll(RegExp(r'[\s\d{}()®©™]+$'), '').trim();
      break;
    }
  }

  return ScanCandidate(pairs: pairs, title: title);
}
