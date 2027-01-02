# Instrument, a preset of Gloss

Steel blue on brushed metal, with low buttons and small corners.

- Design system: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md)
- Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`

## What it changes

- Corner radius: 12 px → 4 px
- Button height: 48 px → 40 px
- Shine: Glossy → Satin
- Page texture: Plain → Brushed metal
- Depth: 100% → 82%
- Typeface: Plus Jakarta Sans → IBM Plex Sans

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `GlossApp` the settings that `main` gives it.

```dart
// Instrument, a preset of Gloss.
// Add the package first: flutter pub add gloss_ui
// It sets everything in IBM Plex Sans: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/assets/fonts/IBMPlexSans.ttf
import 'package:gloss_ui/gloss_ui.dart';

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
  // The corner of a field, which its keys have too.
  const corners = RawCorners.all(RawCorner.small);
  final key = GlossButton.styleFrom(
    corners: corners,
    side: side,
    depth: depth,
    padding: EdgeInsets.symmetric(horizontal: keyPadding),
  );
  // One line round every field of a form, typed in or opened, in the focus's
  // colour while the field has it.
  final field = GlossTextField.styleFrom(corners: corners).copyWith(
    side: WidgetStateProperty.resolveWith(
      (states) => !states.contains(WidgetState.focused)
          ? side
          : side.copyWith(
              color: states.contains(WidgetState.error) ? c.danger : c.focus,
            ),
    ),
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
    checkboxStyle: GlossCheckbox.styleFrom(fixedSize: choice, side: side),
    radioStyle: GlossRadio.styleFrom(fixedSize: choice, side: side),
    textFieldStyle: field,
    selectStyle: field,
    comboboxStyle: field,
    datePickerStyle: field,
    dateRangePickerStyle: field,
    segmentedButtonStyle: GlossSegmentedButton.styleFrom(
      corners: corners,
      side: side,
    ),
  );
}
```
