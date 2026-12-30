import 'package:brutal_ui/brutal_ui.dart';
import 'package:stint_core/stint_core.dart' show LookSettings, LookSlider;

/// What the documentation lets a reader change in Brutalism.
final siteSettings = LookSettings<BrutalThemeData>([
  LookSlider(
    id: 'outline',
    name: 'Outline',
    from: 1,
    // Further, a tick box is nearly filled by its own line.
    to: 4,
    step: .5,
    unit: ' px',
    read: (theme) => theme.borderWidth,
    set: (theme, value) => theme.copyWith(borderWidth: value),
  ),
  LookSlider(
    id: 'shadow',
    name: 'Shadow',
    from: 0,
    to: 10,
    step: 1,
    unit: ' px',
    first: 'None',
    read: (theme) => theme.shadow.offset.dy,
    set: (theme, value) => theme.copyWith(
      shadow: theme.shadow.copyWith(offset: Offset(value, value)),
    ),
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    where: 'From 1 px on, fields stand apart',
    from: 0,
    to: 16,
    step: 1,
    unit: ' px',
    read: _corner,
    set: (theme, value) => value == _corner(theme)
        ? theme
        : theme.copyWith(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(value),
            ),
            // Under the boxes' own corner a style's pills go along with them,
            // as `cornersAt` has it.
            cornerScale: theme.cornerScale.copyWith(
              fullMaxRadius: value < _corner(theme)
                  ? 24 * value / _corner(theme)
                  : null,
            ),
          ),
  ),
]);

/// The corner of [theme]'s boxes, which are square where it names no shape.
double _corner(BrutalThemeData theme) => switch (theme.shape) {
  RoundedRectangleBorder(:final BorderRadius borderRadius) =>
    borderRadius.topLeft.x,
  _ => 0,
};
