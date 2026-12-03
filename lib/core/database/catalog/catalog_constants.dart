/// Costanti del catalogo condivise con la pipeline (pipeline/mtgcatalog/constants.py).
/// Un test verifica che l'ordine dei formati coincida con quello Python.
library;

/// Bitmask dei colori: W=1 U=2 B=4 R=8 G=16.
enum MtgColor {
  white('W', 1),
  blue('U', 2),
  black('B', 4),
  red('R', 8),
  green('G', 16);

  const MtgColor(this.symbol, this.bit);
  final String symbol;
  final int bit;
}

/// Formati nell'ordine dei bit di `legal_mask` (aggiungere solo in coda, come in Python).
const List<String> kFormats = [
  'standard',
  'pioneer',
  'modern',
  'legacy',
  'vintage',
  'commander',
  'pauper',
  'historic',
  'timeless',
  'brawl',
  'standardbrawl',
  'oathbreaker',
  'paupercommander',
  'duel',
  'premodern',
  'alchemy',
  'explorer',
  'gladiator',
  'penny',
  'predh',
];

int formatBit(String format) => 1 << kFormats.indexOf(format);

/// Nomi visualizzati dei formati (uguali in tutte le lingue).
const Map<String, String> kFormatLabels = {
  'standard': 'Standard',
  'pioneer': 'Pioneer',
  'modern': 'Modern',
  'legacy': 'Legacy',
  'vintage': 'Vintage',
  'commander': 'Commander',
  'pauper': 'Pauper',
  'historic': 'Historic',
  'timeless': 'Timeless',
  'brawl': 'Brawl',
  'standardbrawl': 'Standard Brawl',
  'oathbreaker': 'Oathbreaker',
  'paupercommander': 'Pauper Commander',
  'duel': 'Duel Commander',
  'premodern': 'Premodern',
  'alchemy': 'Alchemy',
  'explorer': 'Explorer',
  'gladiator': 'Gladiator',
  'penny': 'Penny Dreadful',
  'predh': 'PreDH',
};

/// Formati mostrati in evidenza (filtri e legalità nella scheda carta).
const List<String> kMainFormats = [
  'standard',
  'pioneer',
  'modern',
  'legacy',
  'vintage',
  'commander',
  'pauper',
  'premodern',
  'paupercommander',
  'oathbreaker',
];

/// Bitmask delle finiture di stampa.
abstract final class FinishBits {
  static const nonfoil = 1;
  static const foil = 2;
  static const etched = 4;
}
