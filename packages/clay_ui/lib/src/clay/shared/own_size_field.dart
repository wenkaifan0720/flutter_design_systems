import 'package:flutter/widgets.dart';

import '../entry.dart';

/// [child], a control of its own size (a number field, a time picker), with
/// [errorText] under it as a text field has it: the field round it is as
/// wide as the control or its message, so it stands in a row too. The same
/// widgets stand with an error and without, so the control keeps its focus
/// as an error comes and goes.
Widget clayOwnSizeField({
  required Widget child,
  required String? errorText,
  bool enabled = true,
}) => IntrinsicWidth(
  child: ClayFormField(errorText: errorText, enabled: enabled, child: child),
);
