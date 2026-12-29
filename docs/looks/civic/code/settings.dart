import 'package:civic_ui/civic_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Civic.
final siteSettings = LookSettings<CivicThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 0,
    to: 16,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.medium,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
  LookSlider(
    id: 'edge',
    name: 'Button edge',
    from: 0,
    to: 7,
    step: 1,
    unit: ' px',
    first: 'None',
    read: (theme) => theme.edge.depth,
    set: (theme, value) =>
        theme.copyWith(edge: theme.edge.copyWith(depth: value)),
  ),
  LookSlider(
    id: 'outline',
    name: 'Outline',
    where: 'Of checkboxes and fields',
    from: 1,
    to: 3,
    step: .5,
    unit: ' px',
    read: (theme) => theme.fieldSide?.width ?? 2,
    set: (theme, value) => theme.copyWith(
      fieldSide: BorderSide(
        color: theme.fieldSide?.color ?? theme.border,
        width: value,
      ),
    ),
  ),
]);

RawCornerScale _corners(CivicThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.medium,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 5),
    small: RawBand(0, 10),
    medium: RawBand(0, 16),
    large: RawBand(0, 24),
    extraLarge: RawBand(0, 28),
  ),
);
