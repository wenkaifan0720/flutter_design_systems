import 'dart:ui' show Color;

import '../theme.dart';

/// A hue's quieter words on its pane: its [FrostedHue.quiet] (a share), or
/// its [FrostedHue.note] when [note] (a note, a due day). An [ink] other than
/// the hue's own is drawn at the same share of its alpha. Plumbing of the
/// components.
Color frostedPaneQuiet(FrostedHue hue, {Color? ink, bool note = false}) {
  if (ink == null || ink == hue.ink) return note ? hue.note : hue.quiet;
  return ink.withValues(alpha: ink.a * (note ? .8 : .72));
}
