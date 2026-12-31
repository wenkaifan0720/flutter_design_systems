# Ledger, a preset of Brutalism

For work: a short blue shadow, compact controls that don’t move when pressed, and an outline for the focus.

- Design system: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md)
- Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`

## What it changes

- Shadow: 4 px → 3 px
- Pressed: sinks → stays
- Lettering: capitals → as written
- Button height: 48 px → 40 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `BrutalApp` the settings that `main` gives it.

```dart
// Ledger, a preset of Brutalism.
// Add the package first: flutter pub add brutal_ui
import 'package:brutal_ui/brutal_ui.dart';

BrutalThemeData themeFor(Brightness brightness) =>
    ledgerStyle(ledgerColors(brightness));

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Ledger: square, a 2 px rule, a short solid shadow in the blue block,
/// compact controls that don't move when pressed, words as written and a
/// focus outline.
BrutalThemeData ledgerStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  density: BrutalDensity.compact,
  shadow: BrutalShadow(offset: const Offset(3, 3), color: colors.blue),
  press: BrutalPress.none,
  lettering: BrutalLettering.asWritten,
  focusStyle: const BrutalFocusStyle(form: BrutalFocusForm.outline),
);

/// Ledger's colours: a deep blue signal, cool pastel blocks.
BrutalColors ledgerColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        signal: dark ? const Color(0xFF8EA6FF) : const Color(0xFF1D3FBF),
        onSignal: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        lead: const Color(0xFFC9D3FF),
        blue: const Color(0xFF7C9CFF),
        pink: const Color(0xFFB8E8D2),
        violet: const Color(0xFFD9CCFF),
      );
}
```
