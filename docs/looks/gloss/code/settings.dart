import 'package:gloss_ui/gloss_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Gloss. How deep its keys and
/// wells are reads in per cent: 100 % is Gloss as it ships.
final siteSettings = LookSettings<GlossThemeData>([
  LookChoice(
    id: 'shine',
    name: 'Shine',
    inOrder: true,
    options: const {
      'matte': 'Matte',
      'satin': 'Satin',
      'glossy': 'Glossy',
      'candy': 'Candy',
    },
    read: _shine,
    set: (theme, value) =>
        value == _shine(theme) ? theme : theme.copyWith(glaze: _glazes[value]),
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    note: 'Buttons stay round',
    from: 3,
    to: 24,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
  LookSlider(
    id: 'depth',
    name: 'Depth',
    from: 40,
    to: 170,
    step: 10,
    unit: '%',
    read: (theme) => theme.wellDepth * 100,
    set: (theme, value) {
      final deep = GlossButton.styleFrom(depth: value / 100);
      return theme.copyWith(
        wellDepth: value / 100,
        buttonStyle: deep.merge(theme.buttonStyle),
        filledButtonStyle: deep.merge(theme.filledButtonStyle),
        iconButtonStyle: deep.merge(theme.iconButtonStyle),
      );
    },
  ),
]);

const _glazes = {
  'matte': GlossGlaze.matte,
  'satin': GlossGlaze.satin,
  'glossy': GlossGlaze.glossy,
  'candy': GlossGlaze.candy,
};

/// The nearest of [_glazes], by how much the shine bends round a face.
String _shine(GlossThemeData theme) => switch (theme.glaze.lens) {
  0 => 'matte',
  < .8 => 'satin',
  < 1.2 => 'glossy',
  _ => 'candy',
};

RawCornerScale _corners(GlossThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 24),
    medium: RawBand(0, 28),
    large: RawBand(0, 30),
    extraLarge: RawBand(0, 36),
  ),
);
