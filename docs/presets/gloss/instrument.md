# Instrument, a preset of Gloss

A measuring instrument: steel blue on brushed metal, low keys and tight corners.

- Look: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md)
- Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`

## What it changes

- Corners: 16 px → 5 px
- Button height: 48 px → 40 px
- Glaze: glossy → satin
- Page: plain → brushed metal
- Relief: 100% → 82%
- Type: Plus Jakarta Sans → IBM Plex Sans

## Its code

It runs as it is; give its theme to the `GlossApp` of your app.

```dart
// Instrument, a preset of Gloss.
// Add the package first: flutter pub add gloss_ui
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

GlossThemeData themeFor(Brightness brightness) => instrumentEdition(brightness);

void main() => runApp(
  GlossApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// A measuring instrument: satin steel blue on brushed metal, low keys, tight corners.
GlossThemeData instrumentEdition(Brightness brightness) => glossEdition(
  brightness,
  gel: const Color(0xff284c70),
  finish: const Color(0xff617e91),
  glaze: GlossGlaze.satin,
  pageTexture: GlossPageTexture.brushed,
  controlHeight: 40,
  corner: 4,
  depth: 0.82,
  line: 1.5,
  weight: FontWeight.w600,
  letterSpacing: 0.7,
  checkbox: 21,
  keyPadding: 13,
  typeface: const RawTypeface(
    family: 'IBM Plex Sans',
    fallback: ['sans-serif'],
  ),
);

/// Gloss in a gel and a finish of its own, with the measures of its keys, fields and choices.
GlossThemeData glossEdition(
  Brightness brightness, {
  required Color gel,
  required Color finish,
  required GlossGlaze glaze,
  required GlossPageTexture pageTexture,
  required double controlHeight,
  required double corner,
  required double depth,
  required double line,
  required FontWeight weight,
  required double letterSpacing,
  double checkbox = 26,
  double keyPadding = 20,
  RawTypeface? typeface,
}) {
  final base = GlossThemeData.from(
    gel: gel,
    finish: finish,
    brightness: brightness,
    typeface: typeface,
  );
  final c = base.colors;
  final side = BorderSide(
    width: line,
    color: Color.lerp(
      c.text,
      c.page,
      brightness == Brightness.light ? .57 : .64,
    )!,
  );
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(corner),
  );
  final key = GlossButton.styleFrom(
    shape: shape,
    side: side,
    depth: depth,
    padding: EdgeInsets.symmetric(horizontal: keyPadding),
  );
  final choice = Size.square(checkbox);
  TextStyle set(TextStyle style) => style.copyWith(
    fontWeight: weight,
    letterSpacing: letterSpacing,
    fontVariations: glossWeightAxis(weight),
  );
  return base.copyWith(
    glaze: glaze,
    pageTexture: pageTexture,
    wellDepth: depth,
    controlHeight: controlHeight,
    textTheme: base.textTheme.copyWith(
      label: set(base.textTheme.label),
      title: set(base.textTheme.title),
    ),
    shapeScheme: base.shapeScheme.copyWith(
      corners: base.shapeScheme.corners.scaled(corner / 12),
    ),
    buttonStyle: key,
    filledButtonStyle: key,
    checkboxStyle: GlossCheckbox.styleFrom(
      fixedSize: choice,
      borderRadius: BorderRadius.circular(corner * .45),
      side: side,
    ),
    radioStyle: GlossRadio.styleFrom(fixedSize: choice, side: side),
    textFieldStyle: GlossTextField.styleFrom(shape: shape, side: side),
    segmentedButtonStyle: GlossSegmentedButton.styleFrom(
      shape: shape,
      side: side,
    ),
  );
}
```
