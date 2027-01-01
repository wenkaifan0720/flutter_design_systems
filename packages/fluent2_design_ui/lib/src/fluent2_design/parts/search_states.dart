// The list under a text field that suggests options: its surface, its rows, and
// what it says while an app's search is on its way, when nothing was found and
// after it failed.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/feedback/spinner.dart';
import '../components/input/field_core.dart';
import '../theme.dart';
import 'keys_shown.dart';

/// The surface round the [list] under a text field.
Widget fluent2OptionsSurface(BuildContext context, Widget list) {
  final t = context.fluent2Theme;
  return Padding(
    // On both sides: the list may open upwards.
    padding: EdgeInsets.symmetric(vertical: t.spacing.xs),
    child: Fluent2PopoverSurface(
      padding: EdgeInsets.all(t.spacing.xs) - fluent2OptionGap(t),
      child: list,
    ),
  );
}

/// An option in that list.
Widget fluent2OptionRow(
  BuildContext context,
  Set<WidgetState> states, {
  required String label,
  Widget? labelWidget,
  Widget? icon,
  String? secondary,
  bool selected = false,
  ({double icon, double label})? columns,
}) => Padding(
  padding: fluent2OptionGap(context.fluent2Theme),
  child: Fluent2OptionSurface(
    content: labelWidget,
    label: label,
    icon: icon,
    secondary: secondary,
    selected: selected,
    columns: columns,
    // The keys' ring shows after a key, as a select's option's does, and not
    // on a list that a press opened.
    highlighted: states.contains(WidgetState.focused) && Fluent2KeysShown.shown,
    states: states,
  ),
);

/// The row shown when nothing was found: [text], or "No results" in the app's
/// language.
Widget fluent2NoMatches(BuildContext context, [String? text]) {
  final t = context.fluent2Theme;
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: t.spacing.s,
      vertical: t.spacing.sNudge,
    ),
    child: Text(
      text ?? RawWidgetsLocalizations.of(context).noResultsLabel,
      style: t.body1.c(t.textTertiary),
    ),
  );
}

/// The row shown while a search is loading.
Widget fluent2SearchLoading(BuildContext context) => Padding(
  padding: const EdgeInsets.symmetric(
    horizontal: Fluent2Spacing.s,
    vertical: Fluent2Spacing.sNudge,
  ),
  child: Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    child: Fluent2Spinner(
      size: Fluent2SpinnerSize.extraTiny,
      label: Text(RawWidgetsLocalizations.of(context).loadingLabel),
      below: false,
    ),
  ),
);

/// The rows shown after a search has failed, with a button to try again.
Widget fluent2SearchFailed(BuildContext context, RawSearchError failure) {
  final t = context.fluent2Theme;
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // The list says it as it appears; the row would say it twice.
      ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: t.spacing.s,
            vertical: t.spacing.sNudge,
          ),
          child: Text(
            words.searchFailedMessage,
            style: t.body1.c(t.textSecondary),
          ),
        ),
      ),
      ExcludeFocus(
        child: RawButton(
          onPressed: failure.retry,
          semanticLabel: words.retryButtonLabel,
          builder: (context, states, _) => Fluent2OptionSurface(
            label: words.retryButtonLabel,
            selected: false,
            highlighted: failure.focused,
            states: states,
          ),
        ),
      ),
    ],
  );
}
