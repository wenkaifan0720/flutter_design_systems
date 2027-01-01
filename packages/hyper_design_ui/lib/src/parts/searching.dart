import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart' show HyperPart;
import 'progress.dart' show HyperSpinner;
import 'select.dart' show HyperMenuRow;

/// What a list of options shows while it searches.
Widget hyperSearching(BuildContext context) {
  final theme = HyperTheme.of(context);
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: 14,
      vertical: HyperPart(context, const [], const {}).room(11),
    ),
    child: Row(
      children: [
        const ExcludeSemantics(child: HyperSpinner(size: 16)),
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
Widget hyperSearchFailed(BuildContext context, RawSearchError error) {
  final theme = HyperTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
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
            child: HyperMenuRow(
              label: Text(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.focused},
            ),
          ),
        ),
      ),
    ],
  );
}
