# Kiosk, a preset of Civic

For a touch screen in a public place: large text, very large controls and checkboxes, and thick borders around fields.

- Design system: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md)
- Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`

## What it changes

- Corner radius: 8 px → 10 px
- Control size: standard → large
- Button edge: 4 px → 6 px
- Link underline: 1.2 px → 2 px
- Notice line: 4 px → 8 px
- Text width: 640 px → 880 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `CivicApp` the settings that `main` gives it.

```dart
// Kiosk, a preset of Civic.
// Add the package first: flutter pub add civic_ui
import 'package:civic_ui/civic_ui.dart';

CivicThemeData themeFor(Brightness brightness) => kiosk.theme(brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Kiosk.
const CivicPreset kiosk = CivicPreset(
  name: 'Kiosk',
  description: 'A touch screen in a public hall: big words, 56-point controls, 48-point checks and radios, heavy field edges and 48-point targets.',
  palette: RawNamedPalette(
    id: 'kiosk',
    label: 'Kiosk',
    swatches: [Color(0xFF3B1F8F)],
    darkSwatches: [Color(0xFFB7A6FF)],
  ),
  style: _style,
);

final _box = CivicStyle.from(fixedSize: const Size.square(48));

final _square = CivicStyle.from(corners: const RawCorners.all(RawCorner.none));

CivicThemeData _style(CivicThemeData base) => base
    .mapText((text) => text.apply(fontSizeFactor: 1.2))
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 2,
          small: 6,
          medium: 10,
          large: 14,
          extraLarge: 18,
        ),
      ),
      density: const RawDensity(horizontal: 2, vertical: 2),
      controlHeight: 56,
      checkboxStyle: _box.merge(_square),
      switchStyle: _square,
      textFieldStyle: _square,
      selectStyle: _square,
      radioStyle: _box,
      tapTargets: const RawTapTargets(
        touch: Size.square(48),
        pointer: Size.square(48),
      ),
      fieldSide: BorderSide(
        color: base.fieldSide?.color ?? base.textPrimary,
        width: 3,
      ),
      edge: const CivicEdge(depth: 6),
      underline: const CivicUnderline(thickness: 2, hoverThickness: 4),
      noticeRule: 8,
      measure: 880,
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
