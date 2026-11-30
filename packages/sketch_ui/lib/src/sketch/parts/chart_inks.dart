/// The inks of a chart's series, for a chart built from Sketch's parts.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The ink of series [index]: the accent, then the theme's tones, each
/// kept readable (3:1) on the paper.
Color sketchSeriesColor(SketchColors c, int index) {
  final tones = [c.accent, c.info, c.success, c.danger, c.warning, c.inkMuted];
  return RawPalette.readableTone(
    tones[index % tones.length],
    on: [c.paper, c.surface],
    ratio: 3,
  );
}
