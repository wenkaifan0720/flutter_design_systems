import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, cornersAt;

/// What the documentation lets a reader change in Fluent 2.
final siteSettings = LookSettings<Fluent2ThemeData>(computers: _computers, [
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 0,
    to: 8,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
]);

/// On a phone its design for phones stays.
final _computers = LookChoice<Fluent2ThemeData>(
  id: 'device',
  name: 'Device',
  options: const {'web': 'Web', 'windows': 'Windows'},
  read: (theme) => theme.device == Fluent2Device.windows ? 'windows' : 'web',
  set: (theme, value) => theme.device == Fluent2Device.mobile
      ? theme
      : theme.copyWith(device: Fluent2Device.values.byName(value)),
);

RawCornerScale _corners(Fluent2ThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 4),
    small: RawBand(0, 8),
    medium: RawBand(0, 12),
    large: RawBand(0, 16),
    extraLarge: RawBand(0, 24),
  ),
);
