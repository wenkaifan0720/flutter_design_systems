# Paper, a preset of Retro Desktop

Rounder corners, a deeper soft bevel, a plain title bar, one reading typeface for every word and figure, the comfortable density, 20-point checks and radios and controls at least 40 high, on a woven desk; its own colours are warm paper and a terracotta accent.

- Design system: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md)
- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`

## What it changes

- Title bar: pinstripes → plain
- Bevel width: 1 px → 2 px

## Its code

It runs as it is; in an app of your own, give the same settings to `RetroDesktopApp`.

```dart
// Paper, a preset of Retro Desktop.
// Add the package first: flutter pub add retro_desktop_ui
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

RetroDesktopThemeData themeFor(Brightness brightness) =>
    presetTheme(paper, brightness);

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

/// Paper: rounder corners, a deeper soft bevel and one reading face, in warm paper and terracotta.
final RetroDesktopPreset paper = (
  name: 'Paper',
  description:
      'Rounder corners, a deeper soft bevel, a plain title bar, one reading typeface for every word and figure, the '
      'comfortable density, 20-point checks and radios and controls at least 40 high, on a woven desk; its own '
      'colours are warm paper and a terracotta accent.',
  style: (theme) {
    // Checks and radios 20 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(20));
    // Buttons, fields and popups at least 40 high, growing with their words.
    final tall = RetroDesktopStyle.from(minimumSize: const Size(0, 40));
    return theme.copyWith(
      desktop: RetroDesktopPattern.weave,
      shapes: const RetroDesktopShapes(
        small: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        medium: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        large: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        button: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      bevel: const RetroDesktopBevel(depth: 2),
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.plain,
      ),
      typeface: const RetroDesktopTypeface(
        chrome: RetroDesktopTypeface.atkinsonNext,
        mono: RetroDesktopTypeface.atkinsonNext,
      ),
      textStyles: const RetroDesktopTextStyles(
        chrome: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        small: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        sub: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        head: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
        big: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
        title: TextStyle(fontSize: 36, fontWeight: FontWeight.w600),
      ),
      density: RetroDesktopDensity.comfortable,
      checkboxTheme: box,
      radioTheme: box,
      defaultButtonTheme: tall,
      buttonTheme: tall,
      textFieldTheme: tall,
      optionTheme: tall,
    );
  },
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    final colors = RetroDesktopColors.from(
      primary: dark ? const Color(0xFFE08A62) : const Color(0xFFB5542D),
      brightness: brightness,
      surface: dark ? const Color(0xFF2B2520) : const Color(0xFFF4EBDD),
    );
    return colors.copyWith(
      // Shadows in its own ink, not the default's indigo.
      shade: dark ? null : colors.text,
      desktop: dark ? const Color(0xFF3A2F26) : const Color(0xFFE3D3BC),
      desktopThreadDark: dark
          ? const Color(0xFF4A3D31)
          : const Color(0xFFD2BE9F),
    );
  },
);
```
