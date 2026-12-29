import 'package:minimal_ui/minimal_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookSettings, LookSlider, LookSwitch, cornersAt;
import 'package:ui_core/ui_core.dart' show RawCorner, RawCornerScale;

/// What the documentation lets a reader change in Minimal.
final siteSettings = LookSettings<MinimalThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 0,
    to: 20,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
  LookSlider(
    id: 'border',
    name: 'Border thickness',
    from: .5,
    to: 2,
    step: .25,
    unit: ' px',
    read: (theme) => theme.borderWidth,
    set: (theme, value) =>
        theme.copyWith(borderWidth: value, hairline: _rule(theme, value)),
  ),
  LookSwitch(
    id: 'shadow',
    name: 'Shadows',
    where: 'Under menus and dialogs',
    read: (theme) => theme.elevation != MinimalElevation.none,
    set: (theme, on) => theme.copyWith(
      elevation: !on
          ? MinimalElevation.none
          : theme.elevation == MinimalElevation.none
          ? MinimalElevation.of(theme.brightness)
          : theme.elevation,
    ),
  ),
]);

/// A rule between rows beside a border of [value]: as much thinner as it is in
/// the theme, and none where the style has none.
double _rule(MinimalThemeData theme, double value) =>
    theme.hairline * value / theme.borderWidth;

RawCornerScale _corners(MinimalThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  extraSmall: 5,
  ranges: MinimalThemeData.shapeRanges,
);
