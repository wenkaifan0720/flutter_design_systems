import 'package:stint_core/stint_core.dart' show LookSettings, LookSlider;
import 'package:streamline_ui/streamline_ui.dart';

/// What the documentation lets a reader change in Streamline.
final siteSettings = LookSettings<StreamlineThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 8,
    to: 34,
    step: 1,
    unit: ' px',
    note: 'Buttons stay round',
    read: (theme) => theme.shapes.card,
    set: (theme, value) => theme.copyWith(shapes: _shapes(theme, value)),
  ),
  LookSlider(
    id: 'rim',
    name: 'Chrome rim',
    from: 1,
    // Further, it covers the initials in a small face.
    to: 5,
    step: .5,
    unit: ' px',
    read: (theme) => theme.shapes.bezel,
    set: (theme, value) =>
        theme.copyWith(shapes: theme.shapes.copyWith(bezel: value)),
  ),
]);

/// The corners with a card's at [card]: all others go along.
StreamlineShapes _shapes(StreamlineThemeData theme, double card) {
  final own = theme.shapes;
  double at(double radius) => (radius * card / own.card).roundToDouble();
  return own.copyWith(
    card: card,
    field: at(own.field),
    menu: at(own.menu),
    row: at(own.row),
    dialog: at(own.dialog),
  );
}
