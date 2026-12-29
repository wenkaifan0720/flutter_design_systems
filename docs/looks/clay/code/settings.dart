import 'package:clay_ui/clay_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Claymorphism. A share of the
/// look's own reads in per cent: 100 % is Claymorphism as it ships.
final siteSettings = LookSettings<ClayThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 4,
    to: 14,
    step: 1,
    unit: ' px',
    // A style's own may lie between two halves.
    read: (theme) => (theme.shapeScheme.corners.small * 2).roundToDouble() / 2,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
  LookSlider(
    id: 'puff',
    name: 'Puffiness',
    from: 30,
    to: 180,
    step: 10,
    unit: '%',
    read: (theme) => (theme.shapeScheme.depth ?? 1) * 100,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(depth: value / 100),
    ),
  ),
  LookSlider(
    id: 'shadow',
    name: 'Shadow',
    from: 30,
    to: 170,
    step: 10,
    unit: '%',
    read: (theme) => theme.relief.shadow * 100,
    set: (theme, value) =>
        theme.copyWith(relief: theme.relief.copyWith(shadow: value / 100)),
  ),
]);

RawCornerScale _corners(ClayThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 9),
    small: RawBand(0, 14),
    medium: RawBand(0, 24),
    large: RawBand(0, 36),
    extraLarge: RawBand(0, 48),
  ),
);
