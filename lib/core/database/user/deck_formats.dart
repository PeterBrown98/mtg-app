import '../catalog/catalog_constants.dart';

/// Formati selezionabili per un mazzo ('casual' = nessuna regola di legalità).
const List<String> kDeckFormats = [
  'commander',
  'standard',
  'pioneer',
  'modern',
  'legacy',
  'vintage',
  'pauper',
  'paupercommander',
  'oathbreaker',
  'brawl',
  'premodern',
  'casual',
];

const String kCasualFormat = 'casual';

/// Formati "singleton con comandante" (100 carte, 1 copia, identità di colore).
const Set<String> kCommanderFormats = {'commander', 'paupercommander', 'brawl', 'oathbreaker'};

String deckFormatLabel(String format, {required String casualLabel}) =>
    format == kCasualFormat ? casualLabel : (kFormatLabels[format] ?? format);
