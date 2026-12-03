import '../../core/database/user/user_tables.dart';
import '../../core/l10n/l10n.dart';

/// Lingue selezionabili per una copia posseduta (codici come su Scryfall).
const List<String> kCardLanguages = ['en', 'it', 'de', 'fr', 'es', 'pt', 'ja', 'ko', 'ru', 'zhs', 'zht'];

extension ItemLabels on AppLocalizations {
  String finishName(CardFinish finish) => switch (finish) {
        CardFinish.nonfoil => priceNonFoil,
        CardFinish.foil => priceFoil,
        CardFinish.etched => finishEtched,
      };

  String conditionName(CardCondition condition) => switch (condition) {
        CardCondition.nm => conditionNm,
        CardCondition.ex => conditionEx,
        CardCondition.gd => conditionGd,
        CardCondition.lp => conditionLp,
        CardCondition.pl => conditionPl,
        CardCondition.po => conditionPo,
      };
}
