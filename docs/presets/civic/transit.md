# Transit, a preset of Civic

Wayfinding signs: bold, tightly set words on a dark sign band, 36-point checks, the deepest button edge, boxed tabs and solid tags.

- Look: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md)
- Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`

## What it changes

- Corners: 8 px → 4 px
- Button edge: 4 px → 6 px
- Link underline: 1.2 px → 2 px
- Tabs: underlined → boxed
- Tags: tinted → solid

## Its code

It runs as it is; in an app of your own, give the same settings to `CivicApp`.

```dart
// Transit, a preset of Civic.
// Add the package first: flutter pub add civic_ui
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

CivicThemeData themeFor(Brightness brightness) => transit.theme(brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Transit.
const CivicPreset transit = CivicPreset(
  name: 'Transit',
  description: 'Wayfinding signs: bold, tightly set words on a dark sign band, 36-point checks, the deepest button edge, boxed tabs and solid tags.',
  palette: RawNamedPalette(
    id: 'transit',
    label: 'Transit',
    swatches: [Color(0xFF0B3D91)],
    darkSwatches: [Color(0xFF8DB6FF)],
  ),
  style: _style,
);

final _box = CivicStyle.from(fixedSize: const Size.square(36));

CivicTextTheme _signs(CivicTextTheme text) {
  final tight = text
      .apply(letterSpacing: -0.3)
      .withHeadings(CivicTextTheme.atkinson, letterSpacing: -0.8, height: 1.05);
  return tight.copyWith(
    caption: tight.caption.copyWith(fontWeight: FontWeight.w700),
    bodySmall: tight.bodySmall.copyWith(fontWeight: FontWeight.w700),
  );
}

CivicThemeData _style(CivicThemeData base) => base
    .mapText(_signs)
    .copyWith(
      shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 2,
          small: 3,
          medium: 4,
          large: 8,
          extraLarge: 12,
        ),
      ),
      checkboxStyle: _box,
      radioStyle: _box,
      // A sign band: the words' ink for the ground, the page's colour for the
      // words, in light mode; in dark mode Civic's own deep band.
      topBarStyle: base.isDark
          ? null
          : CivicStyle.from(
              backgroundColor: base.textPrimary,
              foregroundColor: base.background,
            ),
      edge: const CivicEdge(depth: 6, sinks: false),
      tabForm: CivicTabForm.boxed,
      tagForm: CivicTagForm.solid,
      underline: const CivicUnderline(thickness: 2, hoverThickness: 3),
      motion: CivicMotion.none,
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
