import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Cyberpunk.
final siteSettings = LookSettings<CyberdeckThemeData>([
  LookSlider(
    id: 'cut',
    name: 'Corner cut',
    from: 0,
    to: 15,
    step: 1,
    unit: ' px',
    first: 'None',
    read: (theme) => theme.shapeScheme.corners.medium,
    set: (theme, value) {
      final corners = _corners(theme, value);
      return theme.copyWith(
        shapeScheme: theme.shapeScheme.copyWith(corners: corners),
        cardStyle: _card(theme.cardStyle, corners),
      );
    },
  ),
  LookSlider(
    id: 'width',
    name: 'Outline width',
    from: 1,
    to: 2.5,
    step: .5,
    unit: ' px',
    read: (theme) => theme.shapeScheme.stroke ?? 1,
    set: (theme, value) =>
        theme.copyWith(shapeScheme: theme.shapeScheme.copyWith(stroke: value)),
  ),
  LookChoice(
    id: 'decoration',
    name: 'Decoration',
    inOrder: true,
    options: const {'plain': 'Plain', 'quiet': 'Quiet', 'full': 'Full'},
    read: _decoration,
    set: (theme, value) => value == _decoration(theme)
        ? theme
        : theme.copyWith(effects: _effects[value]),
  ),
]);

const _effects = {
  'full': CyberdeckEffects.full,
  'quiet': CyberdeckEffects.quiet,
  'plain': CyberdeckEffects.plain,
};

/// The nearest of [_effects].
String _decoration(CyberdeckThemeData theme) => theme.effects.frameBrackets
    ? 'full'
    : theme.effects.sectionIndices
    ? 'quiet'
    : 'plain';

/// A card with a line of its own, as Neon line's brackets, names its whole
/// outline, corners and all: it takes theirs from [corners].
CyberdeckStyle? _card(CyberdeckStyle? card, RawCornerScale corners) =>
    switch (card?.shape?.resolve(const {})) {
      CyberdeckCutBorder(:final line) => card!.copyWith(
        shape: WidgetStatePropertyAll(
          CyberdeckCutBorder.from(corners.border(RawCorner.large), line: line),
        ),
      ),
      _ => card,
    };

RawCornerScale _corners(CyberdeckThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.medium,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 6),
    small: RawBand(0, 9),
    medium: RawBand(0, 15),
    large: RawBand(0, 24),
    extraLarge: RawBand(0, 27),
  ),
);
