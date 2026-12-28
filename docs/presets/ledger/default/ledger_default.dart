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
