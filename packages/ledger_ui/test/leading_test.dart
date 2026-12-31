// All texts share the height of their line in one way, an app's own too, and a
// field is as high without a hint.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/text_leading.dart';

void main() {
  testLeading(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    field: (hint, lines) =>
        LedgerTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}
