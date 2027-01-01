import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../text_field.dart' show GlossFieldMessage;
import 'message_under.dart';

/// A control of its own width, such as a stepper, with its error under it.
/// [builder] draws the control and is told whether there is an error, from
/// [errorText] or a form field around it. The widget tree stays the same, so
/// the control keeps the focus.
Widget glossCompactField({
  required String? errorText,
  required bool enabled,
  required Widget Function(BuildContext context, bool wrong) builder,
}) => RawInputDecorator(
  errorText: errorText,
  enabled: enabled,
  builder: (context, parts) => MessageUnder(
    control: parts.control,
    message: ExcludeSemantics(
      child: GlossFieldMessage(errorText: parts.errorText),
    ),
  ),
  child: Builder(
    builder: (context) =>
        builder(context, RawInputDecorator.isErrorOf(context)),
  ),
);
