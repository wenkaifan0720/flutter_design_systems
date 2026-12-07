/// The colours of a chart's series, for a chart built from Sketch's parts.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The colour of series [index]: the accent, then the theme's tones, each as
/// the palette gives it.
Color sketchSeriesColor(SketchColors c, int index) {
  final tones = [c.accent, c.info, c.success, c.danger, c.warning, c.textMuted];
  return tones[index % tones.length];
}
