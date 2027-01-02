import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list_surface.dart';
import 'work_mark.dart';

/// Shown in a list of options while they are loaded.
Widget win95OptionsLoading(BuildContext context) => Win95ListRow(
  label: RawWidgetsLocalizations.of(context).loadingLabel,
  icon: const Win95WorkMark(state: RawWorkState.working, semanticLabel: ''),
  states: const {WidgetState.disabled},
);

/// Shown when the options couldn't be loaded, with a row to try again.
Widget win95OptionsFailed(
  BuildContext context,
  RawSearchError error, {
  Win95Style? style,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final theme = Win95Theme.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      win95Padding(
        context,
        win95Label(
          context,
          Text(words.searchFailedMessage),
          style: theme.textTheme.caption,
          color: theme.colors.secondaryText,
          maxLines: null,
        ),
        start: Win95Theme.isTouched(context) ? 11 : 4,
        top: 3,
        end: 4,
        bottom: 2,
      ),
      // The focus stays in the field: the arrow keys come here from there.
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: error.retry,
          child: Win95ListRow(
            label: words.retryButtonLabel,
            states: {if (error.focused) WidgetState.focused},
            style: style,
          ),
        ),
      ),
    ],
  );
}
