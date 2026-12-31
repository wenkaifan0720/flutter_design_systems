/// What a list of options shows while it searches, when it finds nothing and
/// when the search failed.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../feedback.dart' show StudioSpinner;
import '../select.dart';
import '../theme.dart';
import 'field_rows.dart';

/// [words] in place of the options.
Widget studioNothing(BuildContext context, String words) {
  final theme = StudioTheme.of(context);
  return SizedBox(
    height: RawControlBox.grownHeight(
      context,
      theme.controlHeight,
      theme.textTheme.body,
    ),
    child: Padding(
      padding: EdgeInsetsDirectional.only(
        start: StudioFieldRows.insetOf(context),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          words,
          style: theme.textTheme.body.copyWith(
            color: theme.colors.onDisplayMuted,
          ),
        ),
      ),
    ),
  );
}

/// The line for a search that is running.
Widget studioSearching(BuildContext context) {
  final theme = StudioTheme.of(context);
  return SizedBox(
    height: RawControlBox.grownHeight(
      context,
      theme.controlHeight,
      theme.textTheme.body,
    ),
    child: Padding(
      padding: EdgeInsetsDirectional.only(
        start: StudioFieldRows.insetOf(context),
      ),
      child: Row(
        children: [
          const ExcludeSemantics(child: StudioSpinner(size: 16)),
          const SizedBox(width: StudioSpacing.small),
          Flexible(
            child: Text(
              RawWidgetsLocalizations.of(context).loadingLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.body.copyWith(
                color: theme.colors.onDisplayMuted,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The line for a search that failed, with "Try again" as an option.
Widget studioSearchFailed(BuildContext context, RawSearchError error) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      studioNothing(context, words.searchFailedMessage),
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: error.retry,
            child: StudioMenuRow(
              label: Text(words.retryButtonLabel),
              highlighted: error.focused,
            ),
          ),
        ),
      ),
    ],
  );
}
