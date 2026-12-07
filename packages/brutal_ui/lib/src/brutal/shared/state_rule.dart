import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Resolves the rule separately from the rest of the surface.
extension BrutalStateRule on RawStyleOf {
  /// Error rules keep the danger text colour. Disabled rules fade the app text colour
  /// toward paper. A colour explicitly supplied for that state wins.
  Color? ruleColor(BrutalColors colors) {
    final line = side?.color;
    final rim = sideColor;
    if (line == null && rim == null) return null;
    final disabled = states.contains(WidgetState.disabled);
    if (!disabled && !states.contains(WidgetState.error)) return line ?? rim;
    final rest = at(
      states.difference(const {WidgetState.error, WidgetState.disabled}),
    );
    if (line != null && line != rest.side?.color) return line;
    if (rim != null && rim != rest.sideColor) return rim;
    if (!disabled) return colors.danger;
    // Brutal fades disabled ink 45% toward its paper, as on an inverted row.
    final app = line ?? rim!;
    return Color.lerp(app, colors.paper.withValues(alpha: app.a), .45);
  }

  /// Width of the supplied rule, including an explicitly absent side.
  double ruleWidth(double fallback) {
    final line = side;
    if (line == null) return fallback;
    return line.style == BorderStyle.none ? 0 : line.width;
  }
}
