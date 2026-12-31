// In a browser the signs of the keyboard have a font, in the look's typefaces and in an app's.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    ownTypeface: (home) => LedgerApp(
      theme: LedgerThemeData.light().copyWith(
        typeface: const LedgerTypeface(sans: RawTypeface(family: 'Mine')),
      ),
      currency: 'USD',
      home: home,
    ),
    parts: () => [
      const LedgerKbd(['⌘']),
    ],
  );
}
