import 'dart:ui' show Color;

import 'package:ui_core/ui_core.dart' show RawPalette;

import '../color.dart';

/// The colour of the slice of a donut chart or the part of a meter at [index].
/// One that is like another before it is lighter or darker.
Color expressivePartColor(ExpressiveColorScheme colors, int index) =>
    RawPalette.seriesColor(
      [
        colors.primary,
        colors.tertiary,
        colors.secondary,
        colors.outline,
        colors.inverseSurface,
      ],
      index,
      on: [colors.surface],
      ratio: 3,
    );
