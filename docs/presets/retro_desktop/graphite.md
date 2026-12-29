# Graphite, a preset of Retro Desktop

Greys with no hue anywhere, built fine: a hairline bevel, sharper buttons under heavier rings, 14-point checks and radios, the compact density, capsule tags, a wide focus ring, a pencil hatch on the desk, dithered title bars and the scroll arrows together at the end.

- Design system: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md)
- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`

## What it changes

- Title bar: pinstripes → dither
- Bevel width: 1 px → 0.5 px
- Scroll arrows: none → together
- Heavy lines: 2 px → 3 px

## Its code

It runs as it is; in an app of your own, give the same settings to `RetroDesktopApp`.

```dart
// Graphite, a preset of Retro Desktop.
// Add the package first: flutter pub add retro_desktop_ui
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

RetroDesktopThemeData themeFor(Brightness brightness) =>
    presetTheme(graphite, brightness);

void main() => runApp(
  RetroDesktopApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// A preset: its name, a line on what it is, its style over any colours, and its own colours in light and dark mode.
typedef RetroDesktopPreset = ({
  String name,
  String description,
  RetroDesktopThemeData Function(RetroDesktopThemeData theme) style,
  RetroDesktopColors Function(Brightness brightness) colors,
});

/// [preset]'s theme at [brightness]: its style over its own colours, or over [colors] (another palette of the look's,
/// an app's own) when given.
///
/// `RetroDesktopApp(theme: presetTheme(tealDesk, Brightness.light), darkTheme: presetTheme(tealDesk, Brightness.dark))`
RetroDesktopThemeData presetTheme(
  RetroDesktopPreset preset,
  Brightness brightness, {
  RetroDesktopColors? colors,
}) => preset.style(
  RetroDesktopThemeData(colors: colors ?? preset.colors(brightness)),
);

/// Graphite: greys with no hue anywhere, built fine.
final RetroDesktopPreset graphite = (
  name: 'Graphite',
  description:
      'Greys with no hue anywhere, built fine: a hairline bevel, sharper buttons under heavier rings, 14-point '
      'checks and radios, the compact density, capsule tags, a wide focus ring, a pencil hatch on the desk, dithered '
      'title bars and the scroll arrows together at the end.',
  style: (theme) => theme.copyWith(
    desktop: const RetroDesktopPattern.bitmap([
      '10000000',
      '01000000',
      '00100000',
      '00010000',
      '00001000',
      '00000100',
      '00000010',
      '00000001',
    ]),
    titleBar: const RetroDesktopTitleBar(
      finish: RetroDesktopTitleFinish.dither,
    ),
    shapes: RetroDesktopShapes.platinum.copyWith(
      button: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
    // A bevel of half a point a step: a single device pixel on a 2x screen.
    bevel: const RetroDesktopBevel(depth: .5),
    strokes: const RetroDesktopStrokes(heavy: 3),
    focus: RetroDesktopFocusRing(
      color: theme.colors.highlight,
      width: 3,
      gap: 2,
    ),
    scrollArrows: RetroDesktopScrollArrows.together,
    density: RetroDesktopDensity.compact,
    // Checks and radios 14 square; their reach stays the look's.
    checkboxTheme: RetroDesktopStyle.from(fixedSize: const Size.square(14)),
    radioTheme: RetroDesktopStyle.from(fixedSize: const Size.square(14)),
    // Tags as capsules.
    tagTheme: RetroDesktopStyle.from(shape: const StadiumBorder()),
  ),
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    return RetroDesktopColors.from(
      primary: dark ? const Color(0xFFA8A8A8) : const Color(0xFF3E3E3E),
      brightness: brightness,
    ).copyWith(
      desktop: dark ? const Color(0xFF2A2A2A) : const Color(0xFFBDBDBD),
      desktopThreadDark: dark
          ? const Color(0xFF3A3A3A)
          : const Color(0xFF9A9A9A),
    );
  },
);
```
