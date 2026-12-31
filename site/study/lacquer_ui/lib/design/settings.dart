import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Art Deco.
final siteSettings = LookSettings<LacquerThemeData>([
  LookChoice(
    id: 'frame',
    name: 'Frame',
    options: const {
      'ribbed': 'Ribbed',
      'meander': 'Meander',
      'chevron': 'Chevron',
      'pearl': 'Pearl',
      'stepped': 'Stepped',
      'strips': 'Three strips',
      'plain': 'Plain',
    },
    // Ocean Drive's own.
    styleOnly: const {'strips'},
    read: (theme) =>
        _frames.entries
            .where((entry) => entry.value == theme.ornament.frame)
            .firstOrNull
            ?.key ??
        'strips',
    set: (theme, value) => theme.copyWith(
      ornament: theme.ornament.copyWith(frame: _frames[value]),
    ),
  ),
  LookChoice(
    id: 'metal',
    name: 'Metal',
    options: const {
      'brass': 'Brass',
      'gold': 'Gold',
      'silver': 'Silver',
      'nacre': 'Mother of pearl',
    },
    read: (theme) => theme.ornament.inlay.name,
    set: (theme, value) => theme.copyWith(
      ornament: theme.ornament.copyWith(
        inlay: LacquerInlay.values.byName(value),
      ),
    ),
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner size',
    from: 5,
    to: 20,
    step: 1,
    unit: ' px',
    where: 'Of cards and dialogs',
    read: (theme) => theme.shapeScheme.corners.medium,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
]);

const _frames = {
  'ribbed': LacquerFrame.ribbed,
  'meander': LacquerFrame.meander,
  'chevron': LacquerFrame.chevron,
  'pearl': LacquerFrame.pearl,
  'stepped': LacquerFrame.stepped,
  'plain': LacquerFrame.plain,
};

RawCornerScale _corners(LacquerThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.medium,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 1),
    small: RawBand(0, 2),
    medium: RawBand(0, 20),
    large: RawBand(0, 26),
    extraLarge: RawBand(0, 30),
  ),
);
