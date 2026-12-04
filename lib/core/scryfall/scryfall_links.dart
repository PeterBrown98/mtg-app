/// URL costruiti a partire dai dati del catalogo (non salvati nel database).
library;

enum ScryfallImageSize {
  small('small'), // 146×204
  normal('normal'), // 488×680
  large('large'), // 672×936
  artCrop('art_crop');

  const ScryfallImageSize(this.path);
  final String path;
}

/// Proporzioni di una carta Magic (larghezza / altezza).
const double kCardAspectRatio = 488 / 680;

/// Immagine Scryfall di una stampa (regola deterministica verificata dalla pipeline).
String scryfallImageUrl(
  String scryfallUuid, {
  ScryfallImageSize size = ScryfallImageSize.normal,
  bool back = false,
}) {
  final u = scryfallUuid;
  return 'https://cards.scryfall.io/${size.path}/${back ? 'back' : 'front'}/${u[0]}/${u[1]}/$u.jpg';
}

/// Pagina EDHREC della carta (stesso formato del link fornito da Scryfall).
/// Per le carte multi-faccia si usa il nome della faccia frontale.
Uri edhrecCardUri(String cardName) =>
    Uri.parse('https://edhrec.com/route/?cc=${Uri.encodeQueryComponent(_frontFace(cardName))}');

/// Pagina EDHREC del comandante: `edhrec.com/commanders/<slug>`.
Uri edhrecCommanderUri(String cardName) => Uri.parse('https://edhrec.com/commanders/${edhrecSlug(cardName)}');

/// Slug EDHREC: minuscolo, senza accenti e punteggiatura, spazi → trattini (faccia frontale).
String edhrecSlug(String cardName) {
  const accents = {'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'í': 'i', 'î': 'i',
    'ó': 'o', 'ö': 'o', 'ô': 'o', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ñ': 'n', 'ç': 'c'};
  final lower = _frontFace(cardName).toLowerCase().split('').map((c) => accents[c] ?? c).join();
  return lower
      .replaceAll(RegExp(r"['’,.:!?\x22()]"), '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

/// Pagina Cardmarket del prodotto, o ricerca per nome se l'ID non è disponibile.
Uri cardmarketUri({int? cardmarketId, required String cardName}) => cardmarketId != null
    ? Uri.parse('https://www.cardmarket.com/it/Magic/Products?idProduct=$cardmarketId')
    : Uri.parse('https://www.cardmarket.com/it/Magic/Products/Search'
        '?searchString=${Uri.encodeQueryComponent(_frontFace(cardName))}');

String _frontFace(String name) => name.split(' // ').first;
