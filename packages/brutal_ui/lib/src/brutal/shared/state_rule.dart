import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Resolves the rule separately from the rest of the face.
extension BrutalStateRule on RawStyleOf {
  /// The app's rule ink. A plain side or edge keeps the look's error or
  /// disabled colour. A colour that changes for that state wins.
  Color? ruleColor(BrutalColors colors) {
    final line = side?.color;
    final rim = edge;
    if (line == null && rim == null) return null;
    final disabled = states.contains(WidgetState.disabled);
    if (!disabled && !states.contains(WidgetState.error)) return line ?? rim;
    final rest = at(
      states.difference(const {WidgetState.error, WidgetState.disabled}),
    );
    if (line != null && line != rest.side?.color) return line;
    if (rim != null && rim != rest.edge) return rim;
    return disabled ? colors.disabled : colors.danger;
  }

  /// Width of the supplied rule, including an explicitly absent side.
  double ruleWidth(double fallback) {
    final line = side;
    if (line == null) return fallback;
    return line.style == BorderStyle.none ? 0 : line.width;
  }
}
