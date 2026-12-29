# Newsprint, a preset of Brutalism

Ink and paper only, its identity in its colours (shown in them first): a 3 px double rule and a halftone shadow.

- Design system: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md)
- Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`

## What it changes

- Lines: 2 px → 3 px
- Shadow: 4 px → 6 px
- Shadow fill: solid → dotted

## Its code

It runs as it is; in an app of your own, give the same settings to `BrutalApp`.

```dart
// Newsprint, a preset of Brutalism.
// Add the package first: flutter pub add brutal_ui
import 'package:brutal_ui/brutal_ui.dart';

BrutalThemeData themeFor(Brightness brightness) =>
    newsprintStyle(newsprintColors(brightness));

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Newsprint: a 3 px double rule and a halftone (dotted) shadow.
BrutalThemeData newsprintStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  borderWidth: 3,
  borderLine: BrutalBorderLine.double,
  shadow: const BrutalShadow(
    offset: Offset(6, 6),
    fill: BrutalShadowFill.dotted,
    weight: 1.5,
  ),
);

/// Newsprint's colours, its identity: cream stock, newsprint greys for every
/// block, the ink as the signal.
BrutalColors newsprintColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final paper = dark ? const Color(0xFF1B1915) : const Color(0xFFF3EBD8);
  final ink = dark ? const Color(0xFFF3EBD8) : const Color(0xFF15130F);
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        paper: paper,
        surface: dark ? const Color(0xFF25221C) : const Color(0xFFFBF6EA),
        foreground: ink,
        textMuted: dark ? const Color(0xFFBDB29C) : const Color(0xFF5A5346),
        signal: ink,
        onSignal: paper,
        lead: const Color(0xFFE4DCC8),
        blue: const Color(0xFFD3CAB4),
        pink: const Color(0xFFEDE6D4),
        violet: const Color(0xFFC9C0A9),
      );
}
```
