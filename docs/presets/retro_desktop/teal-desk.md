# Teal desk, a preset of Retro Desktop

The chiselled appearance on a teal dither: the title in a band at the start with buttons at the end, arrows at both ends of a scroll bar, the compact density and the PC's 13-point checks and radios.

- Design system: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md)
- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`

## What it changes

- Title bar: pinstripes → band
- Title: in the middle → at the start
- Window buttons: boxes → buttons
- Bevel: soft → hard
- Scroll arrows: none → split

## Its code

It runs as it is; in an app of your own, give the same settings to `RetroDesktopApp`.

```dart
// Teal desk, a preset of Retro Desktop.
// Add the package first: flutter pub add retro_desktop_ui
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

RetroDesktopThemeData themeFor(Brightness brightness) =>
    presetTheme(tealDesk, brightness);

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

/// Teal desk: the chiselled appearance on a teal dither.
final RetroDesktopPreset tealDesk = (
  name: 'Teal desk',
  description:
      'The chiselled appearance on a teal dither: the title in a band at the start with buttons at the end, arrows '
      'at both ends of a scroll bar, the compact density and the PC\'s 13-point checks and radios.',
  style: (theme) {
    // Checks and radios 13 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(13));
    return theme.copyWith(
      appearance: RetroDesktopAppearance.chisel,
      desktop: RetroDesktopPattern.dither,
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.band,
        centerTitle: false,
        controls: RetroDesktopTitleControls.buttons,
      ),
      scrollArrows: RetroDesktopScrollArrows.split,
      density: RetroDesktopDensity.compact,
      checkboxTheme: box,
      radioTheme: box,
    );
  },
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    return RetroDesktopThemeData.classic(brightness).colors.copyWith(
      desktop: dark ? const Color(0xFF0B4A4A) : const Color(0xFF008080),
      desktopThreadDark: dark
          ? const Color(0xFF083838)
          : const Color(0xFF006A6A),
    );
  },
);
```
