import 'dart:ui' show Color;

import '../theme.dart';

/// A hue's quieter words on its pane: its [FrostedHue.quiet] (a share), or
/// its [FrostedHue.note] when [note] (a note, a due day). An [color] other than
/// the hue's own is drawn at the same share of its alpha. Plumbing of the
/// components.
Color frostedPaneQuiet(FrostedHue hue, {Color? color, bool note = false}) {
  if (color == null || color == hue.foreground) {
    return note ? hue.note : hue.quiet;
  }
  return color.withValues(alpha: color.a * (note ? .8 : .72));
}
