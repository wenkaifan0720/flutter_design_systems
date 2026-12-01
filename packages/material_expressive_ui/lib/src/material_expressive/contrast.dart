/// WCAG contrast measurements for Expressive colour schemes.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'color.dart';

/// A scheme's content and boundary pairs, measured together.
extension ExpressiveContrast on ExpressiveColorScheme {
  /// Every pair that measures below the level asked, by name (`content on primary`,
  /// `onSurfaceVariant on surfaceContainerHighest`, `outline on surface`)
  /// with its ratio; empty when every pair holds.
  ///
  /// The pairs: each role's content colour as Compose pairs them
  /// ([ExpressiveColorScheme.contentColorFor]) and `onSurfaceVariant` on
  /// `surfaceContainerHighest`, measured against [content]; `outline` on
  /// `surface`, a boundary, against [boundary]. An opt-in report for an app
  /// that must meet a standard (WCAG's AA asks words and boundaries of its
  /// own levels): Expressive applies none to an app's colours.
  ///
  /// ```dart
  /// theme.colors.contrastShortfalls(content: textLevel, boundary: edgeLevel)
  /// ```
  Map<String, double> contrastShortfalls({
    required double content,
    required double boundary,
  }) {
    final shortfalls = <String, double>{};
    void hold(String name, Color foreground, Color background, double floor) {
      final ratio = RawPalette.contrastRatio(foreground, background);
      if (ratio < floor) shortfalls[name] = ratio;
    }

    for (final background in ExpressiveColorRole.values) {
      final color = role(background);
      final onColor = contentColorFor(color);
      if (onColor == null) continue;
      hold('content on ${background.name}', onColor, color, content);
    }
    hold(
      'onSurfaceVariant on surfaceContainerHighest',
      onSurfaceVariant,
      surfaceContainerHighest,
      content,
    );
    hold('outline on surface', outline, surface, boundary);
    return shortfalls;
  }
}
