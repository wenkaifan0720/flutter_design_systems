import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import 'charts.dart';

/// The colour of the series or the slice at [index], of
/// [Fluent2ChartHue.categorical]: lighter or darker where it is like another.
Color fluent2SeriesColor(Fluent2ThemeData t, int index) =>
    RawPalette.seriesColor(
      [for (final hue in Fluent2ChartHue.categorical) hue.of(t)],
      index,
      on: [t.colors.neutralBackground1],
      ratio: 3,
    );
