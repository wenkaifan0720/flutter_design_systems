import 'package:stint_core/stint_core.dart' show LookSettings, LookSlider;

/// What the documentation lets a reader change in Liquid Glass: how tinted the glass is, from -1 to 1 as an app gives it, which is all that Apple
/// lets one set.
final siteSettings = LookSettings<double>([
  LookSlider(
    id: 'tint',
    name: 'Tint',
    from: 0,
    to: 100,
    step: 5,
    unit: '%',
    first: 'Clear',
    last: 'Tinted',
    read: (tint) => (tint + 1) * 50,
    set: (_, value) => value / 50 - 1,
  ),
]);
