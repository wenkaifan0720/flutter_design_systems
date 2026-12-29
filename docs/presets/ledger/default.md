# Default, a preset of Ledger

A Flutter design system kept in ink: warm paper, ink rules where other design systems draw boxes, dot leaders, engraved figures and mono amounts, in light and dark mode.

- Design system: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md)
- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `LedgerApp`.

```dart
// Ledger as it ships.
// Add the package first: flutter pub add ledger_ui
import 'package:ledger_ui/ledger_ui.dart';

LedgerThemeData themeFor(Brightness brightness) =>
    LedgerThemeData.fromPalette(LedgerThemeData.defaultPalette, brightness);

void main() => runApp(
  LedgerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    currency: 'USD',
    home: const Center(child: Text('Hello')),
  ),
);
```
