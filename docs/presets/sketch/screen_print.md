# Screen print, a preset of Sketch

Like a poster in three colours: blue lines and text, yellow buttons, mint tags, and a solid shadow slightly out of place.

- Design system: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md)
- Based on: [PlopUI](https://plopui.com), MIT
- Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`

## What it changes

- Corner radius: square → 14 px
- Line thickness: 100% → 180%
- Line wobble: 100% → 50%
- Fill: hatched → flat
- Lines past a corner: 100% → 0%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SketchApp` the settings that `main` gives it.

```dart
// Screen print, a preset of Sketch based on PlopUI (MIT).
// Add the package first: flutter pub add sketch_ui
import 'package:sketch_ui/sketch_ui.dart';

SketchThemeData themeFor(Brightness brightness) =>
    screenPrintStyle(screenPrintPalette(brightness));

void main() => runApp(
  SketchApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Screen print: a poster pulled in a few inks. A broad, even line in the ink
/// of the words, flat fills, keys in a second ink, round corners, and a
/// raised part's shadow solid and a little out of register.
SketchThemeData screenPrintStyle(SketchColors colors) {
  // The second ink, and the words on it.
  const yellow = Color(0xFFF6C445);
  final words = colors.brightness == Brightness.dark
      ? colors.onAccent
      : colors.text;
  return SketchThemeData(
    colors: colors,
    textTheme: SketchTextTheme.from(
      colors,
      handTypeface: SketchTextTheme.shantellSans,
    ),
    pen: const SketchPen(weight: 1.8),
    effects: const SketchEffects(
      wobble: 0.5,
      overshoot: 0,
      secondPass: SketchSecondPass.off,
      hatch: SketchHatch.flat,
    ),
    shapes: SketchShapes.scheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 5,
        small: 10,
        medium: 14,
        large: 18,
        extraLarge: 22,
      ),
    ),
    shadow: SketchShadow(
      offset: const Offset(3, 5),
      color: Color.alphaBlend(
        colors.pencil.withValues(alpha: 0.24),
        colors.paper,
      ),
    ),
    buttonStyle: SketchStyle.from(
      backgroundColor: yellow,
      foregroundColor: words,
    ),
    chipStyle: SketchStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? yellow : null,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? words : null,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? words : null,
      ),
    ),
  );
}

/// Screen print's cobalt on cream, pale cobalt on navy in dark mode.
SketchColors screenPrintPalette(Brightness brightness) =>
    brightness == Brightness.dark
    ? _printed(
        brightness,
        ink: const Color(0xFF9DB0FF),
        text: const Color(0xFFE8ECFF),
        textMuted: const Color(0xFFB4BEEB),
        onInk: const Color(0xFF111A45),
        hairline: const Color(0xFF34407A),
        paper: const Color(0xFF12162B),
        surface: const Color(0xFF1A2040),
        raised: const Color(0xFF222A52),
        sunk: const Color(0xFF0D1021),
      )
    : _printed(
        brightness,
        ink: const Color(0xFF2848D8),
        text: const Color(0xFF1C2E8C),
        textMuted: const Color(0xFF46549E),
        hairline: const Color(0xFFC9D0F0),
      );

/// One ink for the lines and the accent, its darker cut for the words, on
/// cream unless a paper is given.
SketchColors _printed(
  Brightness brightness, {
  required Color ink,
  required Color text,
  required Color textMuted,
  required Color hairline,
  Color onInk = const Color(0xFFFFFFFF),
  Color paper = const Color(0xFFFBF8F0),
  Color surface = const Color(0xFFFFFEFA),
  Color raised = const Color(0xFFFFFFFF),
  Color sunk = const Color(0xFFF1EDE0),
}) => SketchColors.from(brightness: brightness, accent: ink, onAccent: onInk)
    .copyWith(
      paper: paper,
      surface: surface,
      raised: raised,
      sunk: sunk,
      hairline: hairline,
      pencil: ink,
      text: text,
      textMuted: textMuted,
      disabledLine: Color.alphaBlend(ink.withValues(alpha: 0.4), paper),
      disabledText: Color.alphaBlend(textMuted.withValues(alpha: 0.8), paper),
      disabledFill: sunk,
    );
```
