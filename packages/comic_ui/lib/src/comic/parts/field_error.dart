import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../knobs.dart' show ComicSpace;
import '../theme.dart';

/// [child] with [errorText] under it as a text field has it, through ui_core's
/// [RawInputDecorator] (so the control says it is invalid and the message is
/// heard as it appears), the control drawing its own error as in a
/// `ComicFormField`: for a part with no label of the field's. The same widgets
/// stand with an error and without, so the control keeps its focus as an
/// error comes and goes.
///
/// [ownSize]: a control of its own size (a stepper, a time picker) keeps it,
/// its message under its start; else the control takes the field's width.
/// [mergeSemantics] as [RawInputDecorator.mergeSemantics]: false for a group
/// whose choices keep their own nodes.
Widget comicErrorField({
  required Widget child,
  required String? errorText,
  bool enabled = true,
  bool ownSize = false,
  bool? mergeSemantics,
}) {
  return RawInputDecorator(
    errorText: errorText == null || errorText.isEmpty ? null : errorText,
    isError: errorText != null,
    enabled: enabled,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) {
      final t = ComicTheme.of(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: ownSize
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.stretch,
        children: [
          comicFieldTrouble(error: parts.isError, child: parts.control),
          if (parts.error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: ComicSpace.close),
              child: DefaultTextStyle.merge(
                style: t.type.small.copyWith(color: t.colors.tones.danger),
                child: error,
              ),
            ),
        ],
      );
    },
    child: child,
  );
}
