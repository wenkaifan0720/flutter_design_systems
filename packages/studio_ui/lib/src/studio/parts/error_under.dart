import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../lettering.dart';
import '../text_field.dart' show StudioFieldMessage;

/// [child], a control without a label, with [errorText] or [error] under it.
Widget studioErrorUnder({
  required String? errorText,
  required Widget? error,
  required bool enabled,
  CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch,
  required Widget child,
}) {
  final said = errorText == null || errorText.isEmpty
      ? studioPlainText(error)
      : errorText;
  return RawErrorBelow(
    errorText: said ?? errorText,
    error: studioTextOr(error, errorText),
    // The words are the control's hint.
    errorBuilder: (context, shown) =>
        ExcludeSemantics(child: StudioFieldMessage(error: shown)),
    enabled: enabled,
    crossAxisAlignment: crossAxisAlignment,
    child: child,
  );
}
