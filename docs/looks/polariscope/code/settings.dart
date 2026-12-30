import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider;

/// What the documentation lets a reader change in Polariscope.
final siteSettings = LookSettings<PolariscopeThemeData>([
  LookSlider(
    id: 'colour',
    name: 'Colour',
    from: 0,
    to: 100,
    step: 5,
    unit: '%',
    first: 'None',
    read: (theme) => theme.effects.bands.strength * 100,
    set: (theme, value) => theme.copyWith(
      effects: theme.effects.copyWith(
        bands: theme.effects.bands.copyWith(strength: value / 100),
      ),
    ),
  ),
  LookChoice(
    id: 'dye',
    name: 'Dye',
    options: const {'clear': 'Clear', 'amber': 'Amber', 'blue': 'Blue'},
    read: (theme) =>
        _dyes.entries
            .where((entry) => entry.value == theme.dye)
            .firstOrNull
            ?.key ??
        'clear',
    set: (theme, value) => theme.copyWith(dye: _dyes[value]),
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 6,
    to: 28,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapes.plate,
    set: (theme, value) => theme.copyWith(shapes: _shapes(theme, value)),
  ),
]);

const _dyes = {
  'clear': PolariscopeDye.clear,
  'amber': PolariscopeDye.amber,
  'blue': PolariscopeDye.blue,
};

/// The corners with a card's at [plate]: all others go along.
PolariscopeShapes _shapes(PolariscopeThemeData theme, double plate) {
  final own = theme.shapes;
  double at(double radius) =>
      (radius * plate / own.plate * 2).roundToDouble() / 2;
  return PolariscopeShapes(
    control: at(own.control),
    small: at(own.small),
    field: at(own.field),
    plate: plate,
    dialog: at(own.dialog),
    // Under the style's own corner its round ends go along, from 24, half of
    // the tallest usual control.
    fullMaxRadius: plate < own.plate ? 24 * plate / own.plate : null,
  );
}
