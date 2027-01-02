import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu_surface.dart';
import 'work_mark.dart';

/// Shown in a list of options while they are loaded.
Widget macOs9OptionsLoading(BuildContext context) => MacOs9MenuRow(
  label: RawWidgetsLocalizations.of(context).loadingLabel,
  icon: const MacOs9WorkMark(state: RawWorkState.working, semanticLabel: ''),
  states: const {WidgetState.disabled},
);

/// Shown when the options couldn't be loaded, with a row to try again.
Widget macOs9OptionsFailed(
  BuildContext context,
  RawSearchError error, {
  MacOs9Style? style,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final theme = MacOs9Theme.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      macOs9Padding(
        context,
        macOs9Label(
          Text(words.searchFailedMessage),
          style: theme.textTheme.caption,
          color: theme.colors.secondaryText,
          maxLines: null,
        ),
        start: 20,
        top: 3,
        end: 11,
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
          child: MacOs9MenuRow(
            label: words.retryButtonLabel,
            states: {if (error.focused) WidgetState.focused},
            style: style,
          ),
        ),
      ),
    ],
  );
}
