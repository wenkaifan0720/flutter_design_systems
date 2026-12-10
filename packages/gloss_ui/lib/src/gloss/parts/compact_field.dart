import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../text_field.dart' show GlossFieldMessage;

/// A control of its own width (a stepper, a time's drums) as a field: its
/// error under its start, as GlossFieldFrame lays a field's out, the tree
/// the same in error and out so the focus in it stays. [builder] draws the
/// control, told whether it is wrong: by [errorText] or by a form field
/// round it.
Widget glossCompactField({
  required String? errorText,
  required bool enabled,
  required Widget Function(BuildContext context, bool wrong) builder,
}) => RawInputDecorator(
  errorText: errorText,
  enabled: enabled,
  builder: (context, parts) {
    final message = GlossFieldMessage(errorText: parts.errorText);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        parts.control,
        if (parts.errorText != null && !MediaQuery.supportsAnnounceOf(context))
          message
        else
          ExcludeSemantics(child: message),
      ],
    );
  },
  child: Builder(
    builder: (context) =>
        builder(context, RawInputDecorator.isErrorOf(context)),
  ),
);
