import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'message_under.dart';

/// [child], a control of its own size (a number field, a time picker), with
/// [errorText] under it in the danger text colour, as a text field has it.
/// The control keeps the size and place it has alone (it fills a slot it
/// filled, keeps its own width where it had it), and the same widgets stand
/// with an error and without, so it keeps its focus as an error comes and
/// goes.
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

/// [error] as a field draws it under its control: a small step down, in the
/// danger text colour.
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

/// [child], the one button of a part with words of its own round it (a
/// tray's hint), saying [errorText] and that it is wrong, or that a field
/// round the part is. The words round it are read as their own, as they are
/// without an error. Draws nothing: the part draws [clayErrorWords] under
/// itself.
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

/// [errorText] drawn by a part whose button says it ([clayButtonWords]): out
/// of the semantics tree where the platform takes announcements (the button
/// announces it), else a live region, as a field's error line is.
Widget clayErrorWords(BuildContext context, String errorText) =>
    MediaQuery.supportsAnnounceOf(context)
    ? ExcludeSemantics(child: Text(errorText))
    : Semantics(container: true, liveRegion: true, child: Text(errorText));
