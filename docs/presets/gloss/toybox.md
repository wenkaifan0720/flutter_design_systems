# Toybox, a preset of Gloss

Raspberry red, with the tallest and roundest buttons and heavy text.

- Design system: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md)
- Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`

## What it changes

- Corner radius: 12 px → 19 px
- Button height: 48 px → 54 px
- Shine: glossy → candy
- Depth: 100% → 145%
- Text weight: semibold → heavy

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `GlossApp` the settings that `main` gives it.

```dart
// Toybox, a preset of Gloss.
// Add the package first: flutter pub add gloss_ui
import 'package:gloss_ui/gloss_ui.dart';

GlossThemeData themeFor(Brightness brightness) => toyboxEdition(brightness);

void main() => runApp(
  GlossApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// A toy box: raspberry candy, the tallest and roundest keys, heavy words.
GlossThemeData toyboxEdition(Brightness brightness) => glossEdition(
  brightness,
  gel: const Color(0xffc62b6d),
  finish: const Color(0xffeac6c9),
  glaze: GlossGlaze.candy,
  pageTexture: GlossPageTexture.plain,
  controlHeight: 54,
  corner: 19,
  depth: 1.45,
  line: 2,
  weight: FontWeight.w800,
  letterSpacing: 0.4,
  checkbox: 31,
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
