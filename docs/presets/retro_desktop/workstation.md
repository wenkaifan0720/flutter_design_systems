# Workstation, a preset of Retro Desktop

A Unix workstation of the nineties: warm clay plates with a hard two-pixel bevel that sinks when pressed, wells of darker clay, an orange frame and an orange title bar on the window in use, teal keys, a woven teal desk, square corners and a bold sans in place of the pixel face.

- Design system: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md)
- After: [CDE](https://sourceforge.net/projects/cdesktopenv/), LGPL-2.0
- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`

## What it changes

- Title bar: pinstripes → band
- Bevel: soft → hard
- Bevel width: 1 px → 2 px
- Scroll arrows: none → split

## Its code

It runs as it is; in an app of your own, give the same settings to `RetroDesktopApp`.

```dart
// Workstation, a preset of Retro Desktop after CDE (LGPL-2.0).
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

/// The orange a Unix workstation framed the window in use with.
Color _inUse(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFEDA870)
    : const Color(0xFFE8893A);

/// Workstation: a Unix workstation of the nineties, after CDE: clay plates, teal bars and an orange frame round what is
/// in use.
final RetroDesktopPreset workstation = (
  name: 'Workstation',
  description:
      "A Unix workstation of the nineties: warm clay plates with a hard two-pixel bevel that sinks when pressed, "
      "wells of darker clay, an orange frame and an orange title bar on the window in use, teal keys, a woven teal "
      "desk, square corners and a bold sans in place of the pixel face.",
  style: (theme) {
    final colors = theme.colors;
    final inUse = _inUse(colors.brightness);
    // Checks and radios 16 square, orange while chosen; their reach stays the look's.
    final box = RetroDesktopStyle(
      fixedSize: const WidgetStatePropertyAll(Size.square(16)),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? inUse : null,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const Color(0xFF1A1512)
            : null,
      ),
    );
    // Buttons, fields and popups at least 36 high, growing with their words.
    final tall = RetroDesktopStyle.from(minimumSize: const Size(0, 36));
    // Round the window, dialog or sheet in use.
    final frame = BorderSide(color: inUse, width: 5);
    final framed = RetroDesktopStyle.from(side: frame);
    return theme.copyWith(
      shapes: RetroDesktopShapes.chisel,
      bevel: const RetroDesktopBevel(depth: 2, hard: true, insetOnPress: true),
      desktop: RetroDesktopPattern.dither,
      titleBar: RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.band,
        color: inUse,
        textColor: const Color(0xFF1A1512),
      ),
      windowTheme: RetroDesktopStyle(
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? frame : null,
        ),
      ),
      dialogTheme: framed,
      sheetTheme: framed,
      focus: RetroDesktopFocusRing(color: colors.text, width: 2, gap: 0),
      scrollArrows: RetroDesktopScrollArrows.split,
      typeface: const RetroDesktopTypeface(
        chrome: RetroDesktopTypeface.atkinsonNext,
      ),
      textStyles: const RetroDesktopTextStyles(
        chrome: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        small: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        sub: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        head: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        big: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        title: TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
      ),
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
    return RetroDesktopColors.from(
      primary: dark ? const Color(0xFF539FB2) : const Color(0xFF2A6678),
      brightness: brightness,
      surface: dark ? const Color(0xFF4A3F3A) : const Color(0xFFC6B2A8),
    ).copyWith(
      highlightContainer: dark
          ? const Color(0xFF2B4850)
          : const Color(0xFF93B2B9),
      desktop: dark ? const Color(0xFF16323A) : const Color(0xFF3F8394),
      desktopThreadDark: dark
          ? const Color(0xFF0F252C)
          : const Color(0xFF2F6E80),
      bevelLight: dark ? const Color(0xFF85756C) : const Color(0xFFEFE4DD),
      bevelDark: dark ? const Color(0xFF2C2420) : const Color(0xFF8A766C),
      bevelDarker: dark ? const Color(0xFF1B1512) : const Color(0xFF5C4D46),
      outline: dark ? const Color(0xFF120E0C) : const Color(0xFF3B302B),
      control: dark ? const Color(0xFF120E0C) : const Color(0xFF3B302B),
      paper: dark ? const Color(0xFF332A26) : const Color(0xFFB3A198),
      paperDim: dark ? const Color(0xFF2C2420) : const Color(0xFFA9978E),
      controlSurface: dark ? const Color(0xFF6A5B53) : const Color(0xFFD9C9C0),
      divider: dark ? const Color(0xFF5A4D47) : const Color(0xFF97857B),
      text: dark ? const Color(0xFFF6EEE9) : const Color(0xFF14100E),
      textSecondary: dark ? const Color(0xFFD9CCC4) : const Color(0xFF2F2622),
      textTertiary: dark ? const Color(0xFFCBBCB3) : const Color(0xFF382E29),
    );
  },
);
```
