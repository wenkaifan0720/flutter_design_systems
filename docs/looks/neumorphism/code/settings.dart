import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookSettings, LookSlider, cornersAt;

import 'presets/neumorphic_presets.dart';

/// What the documentation lets a reader change in Neumorphism. A share of the
/// look's own reads in per cent: 100 % is Neumorphism as it ships.
final siteSettings = LookSettings<NeumorphicThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 4,
    to: 22,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.medium,
    set: (theme, value) => shapedKeys(
      theme.copyWith(
        shapeScheme: theme.shapeScheme.copyWith(
          corners: _corners(theme, value),
        ),
      ),
    ),
  ),
  LookSlider(
    id: 'depth',
    name: 'Depth',
    from: 30,
    to: 200,
    step: 10,
    unit: '%',
    read: (theme) => (theme.shapeScheme.depth ?? 1) * 100,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(depth: value / 100),
    ),
  ),
  LookSlider(
    id: 'softness',
    name: 'Softness',
    from: 40,
    to: 180,
    step: 10,
    unit: '%',
    read: (theme) => (theme.relief.blur ?? 1) * 100,
    set: (theme, value) =>
        theme.copyWith(relief: theme.relief.copyWith(blur: value / 100)),
  ),
]);

RawCornerScale _corners(NeumorphicThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.medium,
  ranges: NeumorphicThemeData.shapeRanges,
);
