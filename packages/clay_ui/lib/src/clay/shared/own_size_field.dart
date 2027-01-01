import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'message_under.dart';

/// [child], a control with a size of its own, such as a number field, with
/// [errorText] below it. The control keeps its size and its focus when an error
/// comes or goes.
Widget clayOwnSizeField({
  required Widget child,
  required String? errorText,
  bool enabled = true,
}) => RawInputDecorator(
  errorText: errorText,
  isError: errorText != null,
  enabled: enabled,
  builder: (context, parts) => MessageUnder(
    control: parts.control,
    message: switch (parts.error) {
      final error? => clayErrorLine(context, error),
      null => null,
    },
  ),
  child: child,
);

/// The text of an [error] below a control.
Widget clayErrorLine(BuildContext context, Widget error) {
  final theme = ClayTheme.of(context);
  return Padding(
    padding: const EdgeInsetsDirectional.only(top: ClaySpacing.small),
    child: DefaultTextStyle.merge(
      style: theme.textTheme.secondary.copyWith(color: theme.colors.dangerText),
      child: error,
    ),
  );
}

/// [child], the only button of a component, such as of an area for files, with
/// [errorText] for a screen reader. It doesn't draw the text; use
/// [clayErrorWords] for that.
Widget clayButtonWords({
  required Widget child,
  required String? errorText,
  bool enabled = true,
}) => RawInputDecorator(
  errorText: errorText,
  isError: errorText != null,
  enabled: enabled,
  builder: (context, parts) => parts.control,
  child: child,
);

/// Draws the [errorText] of a component whose button has it already for a
/// screen reader ([clayButtonWords]).
Widget clayErrorWords(String errorText) =>
    ExcludeSemantics(child: Text(errorText));
