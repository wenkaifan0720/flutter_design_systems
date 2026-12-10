import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'text_field.dart' show CyberdeckFieldMessage;

/// [child], a part with an error of its own, inside a field that hands
/// [errorText] to it (the part reads it with [RawInputDecorator.isErrorOf]),
/// with the message under it as under a text field.
///
/// It stands whether or not [errorText] is set, so the part keeps the
/// keyboard's focus as an error comes and goes.
Widget cyberdeckErrorField({
  required Widget child,
  required String? errorText,
  bool enabled = true,
  bool? mergeSemantics,
  CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start,
}) => RawInputDecorator(
  errorText: errorText,
  isError: errorText != null,
  enabled: enabled,
  mergeSemantics: mergeSemantics,
  builder: (context, parts) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: crossAxisAlignment,
    children: [
      parts.control,
      // The field says its error; the drawn line is silent.
      if (parts.errorText != null)
        ExcludeSemantics(
          child: CyberdeckFieldMessage(errorText: parts.errorText),
        ),
    ],
  ),
  child: child,
);
