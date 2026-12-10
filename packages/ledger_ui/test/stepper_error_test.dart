// A budget's figure stepper given errorText shows it (decision 2 of the round-2
// state audit): its rings in the danger red, the error under the sum, heard as
// invalid. Before, only a field's stepper drew its error.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(ledgerLoadFonts);
  errorCases({
    // The budget's figure: its rings take the danger red, the error under it.
    'figure stepper, errorText': (
      make: (wrong) => LedgerStepper(
        value: 250,
        labelText: 'Monthly budget',
        errorText: wrong ? 'Over the month' : null,
        onChanged: (_) {},
      ),
      control: find.byType(LedgerStepper),
      part: find.byType(LedgerStepper),
    ),
  });
}
