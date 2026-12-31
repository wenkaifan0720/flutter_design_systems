import 'dart:ui' show Color;

import 'package:ui_core/ui_core.dart' show RawPalette;

import '../color.dart';

/// The colours for a donut chart or a meter, in their order. For more than
/// these use [expressivePartColor].
List<Color> expressivePartColors(ExpressiveColorScheme colors) => [
  for (var i = 0; i < _roles(colors).length; i++)
    expressivePartColor(colors, i),
];

/// The colour of the slice of a donut chart or the part of a meter at [index].
/// One that is like another before it is lighter or darker.
Color expressivePartColor(ExpressiveColorScheme colors, int index) =>
    RawPalette.seriesColor(
      _roles(colors),
      index,
      on: [colors.surface],
      ratio: 3,
    );

List<Color> _roles(ExpressiveColorScheme colors) => [
  colors.primary,
  colors.tertiary,
  colors.secondary,
  colors.outline,
  colors.inverseSurface,
];
