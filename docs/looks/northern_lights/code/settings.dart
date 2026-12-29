import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_core/stint_core.dart' show LookSettings, LookSlider;

/// What the documentation lets a reader change in Northern Lights. 100 % is the
/// light as it ships, and more of it is too much.
final siteSettings = LookSettings<AuroraThemeData>([
  LookSlider(
    id: 'light',
    name: 'Light',
    from: 0,
    to: 100,
    step: 5,
    unit: '%',
    first: 'None',
    read: (theme) => (theme.effects.light ?? 1) * 100,
    set: (theme, value) =>
        theme.copyWith(effects: theme.effects.copyWith(light: value / 100)),
  ),
  LookSlider(
    id: 'height',
    name: 'Height',
    from: 0,
    to: 100,
    step: 5,
    unit: '%',
    first: 'Rim only',
    goneWith: ('light', '0'),
    read: (theme) => (theme.effects.rise ?? 1) * 100,
    set: (theme, value) => theme.copyWith(
      effects: theme.effects.copyWith(
        rise: value / 100,
        curtain: _curtain(theme, value),
      ),
    ),
  ),
  LookSlider(
    id: 'drift',
    name: 'Movement',
    from: 0,
    to: 100,
    step: 5,
    unit: '%',
    first: 'Still',
    goneWith: ('light', '0'),
    read: (theme) => (theme.effects.drift ?? 1) * 100,
    set: (theme, value) =>
        theme.copyWith(effects: theme.effects.copyWith(drift: value / 100)),
  ),
]);

/// The curtain above the light with its height at [value]: they go together,
/// and a style without a curtain stays so.
double _curtain(AuroraThemeData theme, double value) {
  final AuroraEffects(:rise, :curtain) = theme.effects;
  return rise != null && rise > 0 && curtain != null
      ? curtain * value / 100 / rise
      : value / 100;
}
