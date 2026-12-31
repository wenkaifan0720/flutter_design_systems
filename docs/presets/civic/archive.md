# Archive, a preset of Civic

Like an archive: serif headings, square corners, large checkboxes, and thin lines around cards and under links.

- Design system: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md)
- Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`

## What it changes

- Corner radius: 8 px → square
- Button edge: 4 px → 2 px
- Link underline: 1.2 px → 1 px
- Notice line: 4 px → 6 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `CivicApp` the settings that `main` gives it.

```dart
// Archive, a preset of Civic.
// Add the package first: flutter pub add civic_ui
import 'package:civic_ui/civic_ui.dart';

CivicThemeData themeFor(Brightness brightness) => archive.theme(brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Archive.
const CivicPreset archive = CivicPreset(
  name: 'Archive',
  description: 'A records office: serif headings, square corners throughout, 32-point checks and radios, hairline cards, a shallow edge and a thin link line.',
  palette: RawNamedPalette(
    id: 'archive',
    label: 'Archive',
    swatches: [
      Color(0xFF6B3A1F),
      Color(0xFFF1EADF),
      Color(0xFFFFFBF4),
      Color(0xFF2B1D12),
    ],
    darkSwatches: [
      Color(0xFFE6B98C),
      Color(0xFF15110D),
      Color(0xFF1F1913),
      Color(0xFFEDE4D6),
    ],
  ),
  style: _style,
);

final _box = CivicStyle.from(fixedSize: const Size.square(32));

CivicThemeData _style(CivicThemeData base) => base
    .mapText(
      (text) => text.withHeadings(
        CivicTextTheme.fraunces,
        weight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    )
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 0,
          small: 0,
          medium: 0,
          large: 0,
          extraLarge: 0,
        ),
      ),
      checkboxStyle: _box,
      radioStyle: _box,
      // A card on the page's own ground, drawn in a hairline.
      cardStyle: CivicStyle.from(
        backgroundColor: const Color(0x00000000),
        side: BorderSide(color: base.rule),
      ),
      edge: const CivicEdge(depth: 2),
      underline: const CivicUnderline(thickness: 1, hoverThickness: 2),
      noticeRule: 6,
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
