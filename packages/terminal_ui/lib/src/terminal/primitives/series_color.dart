import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The colour of the series at [index] in a chart, or of a part of a meter: the
/// accent colour, then others of the palette. In a palette of one colour they
/// are tones of it.
Color termSeriesColor(TermThemeData theme, int index) => RawPalette.seriesColor(
  [
    theme.accent,
    for (final color in const [
      TermAnsi.magenta,
      TermAnsi.yellow,
      TermAnsi.green,
      TermAnsi.blue,
      TermAnsi.red,
    ])
      color.of(theme.palette),
  ],
  index,
  on: [theme.background],
  ratio: 3,
);
