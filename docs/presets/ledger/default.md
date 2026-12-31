# Default, how Ledger looks without a preset

A design system for Flutter that looks like an account book: warm paper, thin lines in place of boxes, serif headings and amounts in columns.

- Design system: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md)
- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `LedgerApp` the settings that `main` gives it.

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
