import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'label.dart';
import 'message_under.dart';
import 'text_field.dart' show cyberdeckMessageLine;

/// [child] with [errorText] or [error] below it, for a component that isn't a
/// text field. The component keeps its size, its place and the keyboard focus when an error
/// comes or goes.
Widget cyberdeckErrorField({
  required Widget child,
  required String? errorText,
  Widget? error,
  bool enabled = true,
  bool? mergeSemantics,
}) => RawInputDecorator(
  errorText:
      errorText ??
      (error == null ? null : cyberdeckSemanticLabelOf(error) ?? ''),
  isError: errorText != null || error != null,
  enabled: enabled,
  mergeSemantics: mergeSemantics,
  builder: (context, parts) => MessageUnder(
    control: parts.control,
    // The field says its error; the drawn line is silent.
    message: parts.errorText == null
        ? null
        : ExcludeSemantics(
            child: cyberdeckMessageLine(
              context,
              errorText: parts.errorText,
              error: error,
            ),
          ),
  ),
  child: child,
);
