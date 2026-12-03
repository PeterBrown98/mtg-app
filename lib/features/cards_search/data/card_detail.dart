import 'package:drift/drift.dart';

import '../../../core/database/catalog/catalog_database.dart';

/// Stampa con il nome del set.
class PrintingWithSet {
  const PrintingWithSet(this.printing, this.set);
  final Printing printing;
  final CardSet? set;

  String get setName => set?.name ?? printing.setCode.toUpperCase();
}

/// Faccia da visualizzare (oracle inglese + eventuale traduzione).
class FaceView {
  const FaceView({required this.face, this.translation});
  final CardFace face;
  final CardFaceTranslation? translation;
}

/// Tutto ciò che serve alla scheda carta.
class CardDetail {
  const CardDetail({
    required this.card,
    required this.faces,
    required this.translation,
    required this.printings,
  });

  final OracleCard card;
  final List<FaceView> faces;
  final CardTranslation? translation;

  /// Dalla più recente.
  final List<PrintingWithSet> printings;

  PrintingWithSet printingById(int? id) => printings.firstWhere(
        (p) => p.printing.id == id,
        orElse: () => printings.firstWhere(
          (p) => p.printing.id == card.defaultPrintingId,
          orElse: () => printings.first,
        ),
      );
}

extension CardDetailQueries on CatalogDatabase {
  Future<CardDetail> cardDetail(int oracleId, {String translationLang = 'it'}) async {
    final card = await (select(oracleCards)..where((o) => o.id.equals(oracleId))).getSingle();

    final faces = await (select(cardFaces)
          ..where((f) => f.oracleId.equals(oracleId))
          ..orderBy([(f) => OrderingTerm.asc(f.faceIndex)]))
        .get();
    final faceTranslations = {
      for (final t in await (select(cardFaceTranslations)
            ..where((t) => t.oracleId.equals(oracleId) & t.lang.equals(translationLang)))
          .get())
        t.faceIndex: t,
    };
    final translation = await (select(cardTranslations)
          ..where((t) => t.oracleId.equals(oracleId) & t.lang.equals(translationLang)))
        .getSingleOrNull();

    final printingRows = await (select(printings).join([
      leftOuterJoin(sets, sets.code.equalsExp(printings.setCode)),
    ])
          ..where(printings.oracleId.equals(oracleId))
          ..orderBy([
            OrderingTerm.desc(printings.releasedAt),
            OrderingTerm.asc(printings.setCode),
            OrderingTerm.asc(printings.collectorNumber.cast<int>()),
          ]))
        .get();

    return CardDetail(
      card: card,
      faces: [for (final f in faces) FaceView(face: f, translation: faceTranslations[f.faceIndex])],
      translation: translation,
      printings: [
        for (final r in printingRows) PrintingWithSet(r.readTable(printings), r.readTableOrNull(sets)),
      ],
    );
  }
}
