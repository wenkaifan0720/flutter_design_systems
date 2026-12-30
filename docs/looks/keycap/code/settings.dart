import 'package:keycap_ui/keycap_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

import 'presets/keycap_presets.dart' show TypewriterKeyBorder, typewriterKeys;

/// What the documentation lets a reader change in Keycap.
final siteSettings = LookSettings<KeycapThemeData>([
  LookChoice(
    id: 'shape',
    name: 'Key shape',
    options: const {
      'tall': 'Tall',
      'classic': 'Classic',
      'low': 'Low',
      'flat': 'Flat',
    },
    read: _shape,
    set: (theme, value) => value == _shape(theme)
        ? theme
        : theme.copyWith(profile: _profiles[value]!.$1),
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 3,
    to: 12,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) {
      final cut = theme.copyWith(
        shapeScheme: theme.shapeScheme.copyWith(
          corners: _corners(theme, value),
        ),
      );
      return theme.buttonStyle?.shape?.resolve(const {}) is TypewriterKeyBorder
          ? typewriterKeys(cut)
          : cut;
    },
  ),
  LookSlider(
    id: 'well',
    name: 'Well depth',
    from: 0,
    to: 6,
    step: .5,
    unit: ' px',
    first: 'Flat',
    read: (theme) => theme.wellDepth,
    set: (theme, value) => theme.copyWith(wellDepth: value),
  ),
]);

const _profiles = {
  'tall': (KeycapProfile.sa, 'sa'),
  'classic': (KeycapProfile.classic, 'classic'),
  'low': (KeycapProfile.lowSculpted, 'lowSculpted'),
  'flat': (KeycapProfile.chiclet, 'chiclet'),
};

/// The nearest of [_profiles]: a key is as tall as its front shows.
String _shape(KeycapThemeData theme) => switch (theme.profile.front) {
  < .05 => 'flat',
  < .15 => 'low',
  < .25 => 'classic',
  _ => 'tall',
};

RawCornerScale _corners(KeycapThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 12),
    medium: RawBand(0, 17),
    large: RawBand(0, 23),
    extraLarge: RawBand(0, 23),
  ),
);
