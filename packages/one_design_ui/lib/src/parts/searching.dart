import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart' show OnePart;
import 'progress.dart' show OneSpinner;
import 'select.dart' show OneMenuRow;

/// What a list of options shows while it searches.
Widget oneSearching(BuildContext context) {
  final theme = OneTheme.of(context);
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: 24,
      vertical: OnePart(context, const [], const {}).room(13),
    ),
    child: Row(
      children: [
        const ExcludeSemantics(child: OneSpinner(size: 16)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
          ),
        ),
      ],
    ),
  );
}

/// What a list of options shows when the search failed, with a row that tries again.
Widget oneSearchFailed(BuildContext context, RawSearchError error) {
  final theme = OneTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 11, 24, 6),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.secondary.copyWith(
            color: theme.colors.inkMuted,
          ),
        ),
      ),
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
            child: OneMenuRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.hovered},
            ),
          ),
        ),
      ),
    ],
  );
}
