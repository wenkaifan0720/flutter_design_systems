import 'package:comic_ui/comic_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Comic.
final siteSettings = LookSettings<ComicThemeData>([
  LookSlider(
    id: 'outline',
    name: 'Outline',
    from: 1.5,
    to: 4,
    step: .25,
    unit: ' px',
    read: (theme) => theme.pen.weight ?? theme.shapeScheme.stroke ?? 2.5,
    set: (theme, value) =>
        theme.copyWith(pen: theme.pen.copyWith(weight: value)),
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 0,
    to: 16,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.large,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
  LookSlider(
    id: 'shadow',
    name: 'Shadow',
    from: 0,
    to: 160,
    step: 10,
    unit: '%',
    first: 'None',
    read: (theme) => (theme.print.depth ?? 1) * 100,
    set: (theme, value) =>
        theme.copyWith(print: theme.print.copyWith(depth: value / 100)),
  ),
]);

RawCornerScale _corners(ComicThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.large,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 6),
    small: RawBand(0, 8),
    medium: RawBand(0, 12),
    large: RawBand(0, 16),
    extraLarge: RawBand(0, 20),
  ),
);
