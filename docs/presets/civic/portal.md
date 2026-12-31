# Portal, a preset of Civic

For people who come back often: compact controls, small checkboxes, thin lines around cards and a light header.

- Design system: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md)
- Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`

## What it changes

- Corner radius: 8 px → 12 px
- Control size: Standard → Compact
- Button edge: 4 px → 2 px
- Link underline: 1.2 px → 1 px
- Text width: 640 px → 600 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `CivicApp` the settings that `main` gives it.

```dart
// Portal, a preset of Civic.
// Add the package first: flutter pub add civic_ui
import 'package:civic_ui/civic_ui.dart';

CivicThemeData themeFor(Brightness brightness) => portal.theme(brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Portal.
const CivicPreset portal = CivicPreset(
  name: 'Portal',
  description: 'An account portal for repeat visits: compact 40-point controls, small checks and radios, hairline cards and a light header.',
  palette: RawNamedPalette(
    id: 'portal',
    label: 'Portal',
    swatches: [Color(0xFF2A5DB0), Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFF9DBDF5), Color(0xFF111519), Color(0xFF111519)],
  ),
  style: _style,
);

final _box = CivicStyle.from(fixedSize: const Size.square(20));

final _square = CivicStyle.from(corners: const RawCorners.all(RawCorner.none));

CivicThemeData _style(CivicThemeData base) => base
    .mapText((text) => text.apply(fontSizeFactor: 0.9))
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 3,
          small: 6,
          medium: 12,
          large: 16,
          extraLarge: 20,
        ),
      ),
      density: RawDensity.compact,
      controlHeight: 40,
      checkboxStyle: _box.merge(_square),
      switchStyle: _square,
      textFieldStyle: _square,
      selectStyle: _square,
      radioStyle: _box,
      // Cards stand on the page in a hairline, not a fill of their own.
      cardStyle: CivicStyle.from(side: BorderSide(color: base.rule)),
      // A light header: the page's colour, the words' ink, a thin rule.
      topBarStyle: CivicStyle.from(
        backgroundColor: base.background,
        foregroundColor: base.textPrimary,
        side: BorderSide(color: base.rule),
      ),
      edge: const CivicEdge(depth: 2),
      underline: const CivicUnderline(thickness: 1, hoverThickness: 2),
      measure: 600,
    );

/// One of Civic's presets.
class CivicPreset {
  /// A preset called [name].
  const CivicPreset({
    required this.name,
    required this.description,
    required this.palette,
    required this.style,
  });

  /// Its name, as a picker shows it.
  final String name;

  /// One line on what it is.
  final String description;

  /// Its own colours: its action, then the ground, the page and the words, in light and dark mode.
  final RawNamedPalette palette;

  /// Its style over a theme in any palette: shapes, the button's edge, the link line, the field's side, the notice's
  /// rule, the measure, the tap floors and motion. Where it needs an ink it takes it from the theme's colours.
  final CivicThemeData Function(CivicThemeData base) style;

  /// The preset at [brightness], in [palette] (its own unless given).
  CivicThemeData theme(Brightness brightness, {RawNamedPalette? palette}) =>
      style(CivicThemeData.fromPalette(palette ?? this.palette, brightness));
}
```
