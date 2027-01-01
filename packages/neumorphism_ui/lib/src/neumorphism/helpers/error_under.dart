// The error under a control that has no label of its own.
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'eased_lines.dart';
import 'error_line.dart';

/// [child] with [errorText] under it, which the control says as its hint.
Widget neumorphicErrorUnder({
  required String? errorText,
  required bool enabled,
  required Widget child,
}) => RawErrorBelow(
  errorText: errorText,
  enabled: enabled,
  mergeSemantics: false,
  errorBuilder: (context, error) =>
      NeumorphicHintSlot(child: NeumorphicErrorLine(live: false, child: error)),
  // The part is heard as invalid.
  child: Semantics(
    validationResult: errorText == null
        ? SemanticsValidationResult.none
        : SemanticsValidationResult.invalid,
    child: child,
  ),
);
