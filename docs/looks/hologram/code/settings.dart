import 'package:hologram_ui/hologram_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider;

/// What the documentation lets a reader change in Hologram. A share of the
/// look's own reads in per cent: 100 % is Hologram as it ships.
final siteSettings = LookSettings<HologramThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 0,
    to: 26,
    step: 1,
    unit: ' px',
    read: (theme) => theme.panelRadius,
    set: (theme, value) => theme.copyWith(
      panelRadius: value,
      controlRadius: _control(value),
      // Under a style's own corner its round ends go along, from 24, half of
      // the tallest usual control.
      fullMaxRadius: value < theme.panelRadius
          ? 24 * value / theme.panelRadius
          : null,
    ),
  ),
  LookChoice(
    id: 'lines',
    name: 'Light lines',
    inOrder: true,
    options: const {
      'off': 'Off',
      'fine': 'Fine',
      'normal': 'Normal',
      'coarse': 'Coarse',
    },
    read: _lines,
    set: (theme, value) {
      if (value == _lines(theme)) return theme;
      final (raster, pitch) = _drawn(theme, value);
      return theme.copyWith(
        effects: theme.effects.copyWith(raster: raster, pitch: pitch),
      );
    },
  ),
  LookSlider(
    id: 'glow',
    name: 'Glow',
    from: 0,
    to: 250,
    step: 10,
    unit: '%',
    first: 'None',
    note: 'Clearest in dark mode',
    read: (theme) => theme.effects.bloom * 100,
    set: (theme, value) =>
        theme.copyWith(effects: theme.effects.copyWith(bloom: value / 100)),
  ),
]);

/// A button's corner beside a panel's of [panel]: 10 beside the look's 14.
double _control(double panel) => (panel * 10 / 14 * 2).roundToDouble() / 2;

String _lines(HologramThemeData theme) => switch (theme.effects) {
  HologramEffects(raster: 0) => 'off',
  HologramEffects(pitch: < 3) => 'fine',
  HologramEffects(pitch: > 4) => 'coarse',
  _ => 'normal',
};

/// How strong the lines are and how far apart, as strong as [theme] has them.
(double raster, double pitch) _drawn(HologramThemeData theme, String value) {
  final own = theme.effects.raster;
  return switch (value) {
    'off' => (0, theme.effects.pitch),
    'fine' => (own > 0 ? own : 1, 2),
    'coarse' => (own > 0 ? own : 1, 6),
    _ => (own > 0 ? own : 1, 3),
  };
}
