import 'package:material_ui/material_ui.dart';

import '../../core/database/catalog/catalog_constants.dart';
import '../../core/database/user/user_tables.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import 'data/deck_analysis.dart';

enum DeckGrouping { type, cmc, color, category }

IconData boardIcon(DeckBoard board) => switch (board) {
      DeckBoard.commander => Icons.workspace_premium_outlined,
      DeckBoard.main => Icons.style_outlined,
      DeckBoard.sideboard => Icons.swap_vert_rounded,
      DeckBoard.maybeboard => Icons.help_outline_rounded,
    };

extension DeckLabels on AppLocalizations {
  String grouping(DeckGrouping g) => switch (g) {
        DeckGrouping.type => groupType,
        DeckGrouping.cmc => sortCmc,
        DeckGrouping.color => filterColors,
        DeckGrouping.category => groupCategory,
      };

  String boardName(DeckBoard board) => switch (board) {
        DeckBoard.commander => boardCommander,
        DeckBoard.main => boardMain,
        DeckBoard.sideboard => boardSideboard,
        DeckBoard.maybeboard => boardMaybeboard,
      };

  String colorName(MtgColor color) => switch (color) {
        MtgColor.white => colorWhite,
        MtgColor.blue => colorBlue,
        MtgColor.black => colorBlack,
        MtgColor.red => colorRed,
        MtgColor.green => colorGreen,
      };

  String issueText(DeckIssue issue) => switch (issue.kind) {
        DeckIssueKind.deckSize => issueDeckSize(issue.count ?? 0, issue.expected ?? 0),
        DeckIssueKind.sideboardTooBig => issueSideboard(issue.count ?? 0, issue.expected ?? 0),
        DeckIssueKind.noCommander => issueNoCommander,
        DeckIssueKind.tooManyCopies => issueTooManyCopies(issue.cardName ?? '', issue.count ?? 0, issue.expected ?? 0),
        DeckIssueKind.notLegal => issueNotLegal(issue.cardName ?? ''),
        DeckIssueKind.outsideIdentity => issueOutsideIdentity(issue.cardName ?? ''),
      };
}

class OwnershipDot extends StatelessWidget {
  const OwnershipDot({super.key, required this.color, this.size = 10});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

Color ownershipColor(Ownership o) => switch (o) {
      Ownership.exact => AppColors.positive,
      Ownership.otherPrinting => AppColors.warning,
      Ownership.missing => AppColors.negative,
    };
