# Quayside, a preset of Civic

A harbour town, led by its sea-green colours and soft shapes: rounded checks, round fields and buttons, a soft edge and lighter headings.

- Design system: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md)
- Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`

## What it changes

- Corners: 8 px → 12 px
- Button edge: 4 px → 2 px
- Link underline: 1.2 px → 1.6 px
- Text width: 640 px → 720 px

## Its code

It runs as it is; in an app of your own, give the same settings to `CivicApp`.

```dart
// Quayside, a preset of Civic.
// Add the package first: flutter pub add civic_ui
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

CivicThemeData themeFor(Brightness brightness) => quayside.theme(brightness);

void main() => runApp(
  CivicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Quayside.
const CivicPreset quayside = CivicPreset(
  name: 'Quayside',
  description: 'A harbour town, led by its sea-green colours and soft shapes: rounded checks, round fields and buttons, a soft edge and lighter headings.',
  palette: RawNamedPalette(
    id: 'quayside',
    label: 'Quayside',
    swatches: [Color(0xFF005F69)],
    darkSwatches: [Color(0xFF6FD3DC)],
  ),
  style: _style,
);

final _check = CivicStyle.from(
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(6)),
  ),
);

final _round = CivicStyle.from(
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  ),
);

CivicThemeData _style(CivicThemeData base) => base
    .mapText(
      (text) => text.withHeadings(
        CivicTextTheme.atkinson,
        weight: FontWeight.w400,
        height: 1.3,
      ),
    )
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
      checkboxStyle: _check,
      textFieldStyle: _round,
      selectStyle: _round,
      primaryButtonStyle: _round,
      secondaryButtonStyle: _round,
      startButtonStyle: _round,
      destructiveButtonStyle: _round,
      // In light mode the band in the town's own colour, not a deep shade of it; in
      // dark mode Civic's deep band, which never outshines the page.
      topBarStyle: base.isDark
          ? null
          : CivicStyle.from(
              backgroundColor: base.action,
              foregroundColor: base.onAction,
            ),
      edge: const CivicEdge(depth: 2),
      underline: const CivicUnderline(
        thickness: 1.6,
        style: TextDecorationStyle.dotted,
      ),
      measure: 720,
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
