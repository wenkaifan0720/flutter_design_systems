# Building blocks, a preset of Brutalism

Like toy bricks: small round corners and a short black shadow, on a page in a pale colour.

- Design system: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md)
- Based on: [Neobrutalism components](https://www.neobrutalism.dev), MIT
- Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`

## What it changes

- Corner radius: square → 5 px
- Lettering: capitals → as written

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `BrutalApp` the settings that `main` gives it.

```dart
// Building blocks, a preset of Brutalism based on Neobrutalism components (MIT).
// Add the package first: flutter pub add brutal_ui
import 'package:brutal_ui/brutal_ui.dart';

BrutalThemeData themeFor(Brightness brightness) =>
    buildingBlocksStyle(buildingBlocksColors(brightness));

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Building blocks: 5 px corners, a 2 px rule, a short solid shadow and words
/// as written.
BrutalThemeData buildingBlocksStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
  shadow: const BrutalShadow(offset: Offset(4, 4)),
  lettering: BrutalLettering.asWritten,
);

/// Building blocks' colours: a sky blue page, a blue signal, and red, yellow
/// and green blocks; a deep blue page in dark mode.
BrutalColors buildingBlocksColors(Brightness brightness) => _blocks(
  brightness,
  page: const Color(0xFFDBEAFE),
  signal: const Color(0xFF5294FF),
  darkPage: const Color(0xFF14203F),
  darkSurface: const Color(0xFF1E2D57),
);

/// White pieces on [page], the one to press in [signal].
BrutalColors _blocks(
  Brightness brightness, {
  required Color page,
  required Color signal,
  required Color darkPage,
  required Color darkSurface,
}) {
  final dark = brightness == Brightness.dark;
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        paper: dark ? darkPage : page,
        surface: dark ? darkSurface : const Color(0xFFFFFFFF),
        signal: signal,
        onSignal: const Color(0xFF000000),
        lead: const Color(0xFFFACC00),
        blue: const Color(0xFF7DB2FF),
        pink: const Color(0xFFFF8A8C),
        violet: const Color(0xFF05E17A),
      );
}
```
