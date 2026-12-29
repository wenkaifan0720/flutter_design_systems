import 'package:sketch_ui/sketch_ui.dart';
import 'package:stint_core/stint_core.dart' show LookSettings, LookSlider;

/// What the documentation lets a reader change in Sketch. A share of the
/// look's own reads in per cent: 100 % is Sketch as it ships.
final siteSettings = LookSettings<SketchThemeData>([
  LookSlider(
    id: 'wobble',
    name: 'Line wobble',
    from: 0,
    to: 200,
    step: 10,
    unit: '%',
    read: (theme) => theme.effects.wobble * 100,
    set: (theme, value) =>
        theme.copyWith(effects: theme.effects.copyWith(wobble: value / 100)),
  ),
  LookSlider(
    id: 'curve',
    name: 'Line curve',
    from: 0,
    // Further, a tall panel's side bends into its words.
    to: 100,
    step: 10,
    unit: '%',
    read: (theme) => theme.effects.bowing * 100,
    set: (theme, value) =>
        theme.copyWith(effects: theme.effects.copyWith(bowing: value / 100)),
  ),
  LookSlider(
    id: 'line',
    name: 'Line thickness',
    from: 60,
    to: 200,
    step: 10,
    unit: '%',
    read: (theme) => theme.pen.weight * 100,
    set: (theme, value) =>
        theme.copyWith(pen: theme.pen.copyWith(weight: value / 100)),
  ),
]);
