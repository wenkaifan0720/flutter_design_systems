# Workstation, a preset of Retro Desktop

A hard two-pixel bevel that sinks when pressed, bricks on the desk, a gradient title bar with its title at the start and buttons at the end, split scroll arrows, the comfortable density, 16-point checks and radios, controls at least 36 high and the aligned mono face to read, as a terminal's.

- Look: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md)
- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`

## What it changes

- Title bar: pinstripes → gradient
- Title: in the middle → at the start
- Window buttons: boxes → buttons
- Bevel: soft → hard
- Bevel width: 1 px → 2 px
- Scroll arrows: none → split

## Its code

It runs as it is; in an app of your own, give the same settings to `RetroDesktopApp`.

```dart
// Workstation, a preset of Retro Desktop.
// Add the package first: flutter pub add retro_desktop_ui
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

RetroDesktopThemeData themeFor(Brightness brightness) =>
    presetTheme(workstation, brightness);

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

/// Workstation: a hard two-pixel bevel and the aligned mono face to read, in the default's colours.
final RetroDesktopPreset workstation = (
  name: 'Workstation',
  description:
      "A hard two-pixel bevel that sinks when pressed, bricks on the desk, a gradient title bar with its title at the "
      "start and buttons at the end, split scroll arrows, the comfortable density, 16-point checks and radios, "
      "controls at least 36 high and the aligned mono face to read, as a terminal's.",
  style: (theme) {
    // Checks and radios 16 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(16));
    // Buttons, fields and popups at least 36 high, growing with their words.
    final tall = RetroDesktopStyle.from(minimumSize: const Size(0, 36));
    return theme.copyWith(
      bevel: const RetroDesktopBevel(depth: 2, hard: true, insetOnPress: true),
      desktop: RetroDesktopPattern.bricks,
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.gradient,
        centerTitle: false,
        controls: RetroDesktopTitleControls.buttons,
      ),
      scrollArrows: RetroDesktopScrollArrows.split,
      density: RetroDesktopDensity.comfortable,
      typeface: const RetroDesktopTypeface(
        body: RetroDesktopTypeface.atkinsonMono,
      ),
      checkboxTheme: box,
      radioTheme: box,
      defaultButtonTheme: tall,
      buttonTheme: tall,
      textFieldTheme: tall,
      optionTheme: tall,
    );
  },
  colors: (brightness) => RetroDesktopThemeData.classic(brightness).colors,
);
```
