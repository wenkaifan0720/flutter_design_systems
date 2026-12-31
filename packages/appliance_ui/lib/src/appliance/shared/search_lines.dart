// What a list that is searched says while it looks, when that failed, and when nothing
// fits.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart';
import '../menus.dart';
import '../theme.dart';
import 'field_rows.dart';

/// The style of a suggestion, whose text begins at the same line as that of the
/// field.
const ApplianceStyle applianceOnTheWords = ApplianceStyle(
  padding: WidgetStatePropertyAll(
    EdgeInsets.symmetric(
      horizontal: ApplianceSpacing.medium - ApplianceSpacing.tight,
    ),
  ),
);

/// The row of a list in which nothing fits the text.
Widget applianceNothing(BuildContext context, String words) {
  final theme = ApplianceTheme.of(context);
  return SizedBox(
    height: theme.controlHeight,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ApplianceFieldRows.insetOf(context),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          words,
          style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
        ),
      ),
    ),
  );
}

/// The row of a list while it is searching.
Widget applianceSearching(BuildContext context) {
  final theme = ApplianceTheme.of(context);
  return SizedBox(
    height: theme.controlHeight,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ApplianceFieldRows.insetOf(context),
      ),
      child: Row(
        children: [
          const ApplianceProgressRing(
            size: ApplianceSpacing.regular,
            stroke: ApplianceSpacing.nudge,
          ),
          const SizedBox(width: ApplianceSpacing.small),
          Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
          ),
        ],
      ),
    ),
  );
}

/// The row of a list when a search failed, with a button to try again.
Widget applianceSearchFailed(BuildContext context, RawSearchError error) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // ui_core's node already says the failure.
      ExcludeSemantics(
        child: applianceNothing(context, words.searchFailedMessage),
      ),
      // The keys reach it from the field (Down), never by Tab.
      ExcludeFocus(
        child: RawButton(
          onPressed: error.retry,
          semanticLabel: words.retryButtonLabel,
          excludeSemantics: true,
          builder: (context, states, _) => ApplianceMenuRow(
            style: applianceOnTheWords,
            label: Text(words.retryButtonLabel),
            states: {...states, if (error.focused) WidgetState.focused},
          ),
        ),
      ),
    ],
  );
}
