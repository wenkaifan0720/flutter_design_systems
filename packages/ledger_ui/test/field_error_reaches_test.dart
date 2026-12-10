// A LedgerField in error passes it to the control inside it (S2 of the round-2
// state audit), and its own typed line takes it: the danger rule or rim,
// heard as invalid.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(ledgerLoadFonts);
  errorCases({
    'figure stepper in a field': (
      make: (wrong) => LedgerField(
        labelText: 'Budget',
        errorText: wrong ? 'Over the month' : null,
        child: LedgerStepper(
          value: 250,
          labelText: 'Monthly budget',
          onChanged: (_) {},
        ),
      ),
      control: find.byType(LedgerStepper),
      part: find.byType(LedgerStepper),
    ),
    'checkbox in a field': (
      make: (wrong) => LedgerField(
        labelText: 'Terms',
        errorText: wrong ? 'Accept the terms' : null,
        child: LedgerCheckbox(value: false, onChanged: (_) {}),
      ),
      control: find.byType(LedgerCheckbox),
      part: find.byType(LedgerCheckbox),
    ),
    'radios in a field': (
      make: (wrong) => LedgerField(
        labelText: 'Plan',
        errorText: wrong ? 'Choose a plan' : null,
        child: RadioGroup<int>(
          groupValue: null,
          onChanged: (_) {},
          child: const Column(
            children: [
              LedgerRadio<int>(value: 1, label: Text('Monthly')),
              LedgerRadio<int>(value: 2, label: Text('Yearly')),
            ],
          ),
        ),
      ),
      control: find.byType(LedgerRadio<int>),
      part: find.byType(LedgerRadio<int>),
    ),
    'typed line, errorText': (
      make: (wrong) => LedgerField(
        labelText: 'Note',
        hintText: 'What it is for',
        errorText: wrong ? 'Say what it is for' : null,
      ),
      // The line the text is typed on, its rule at its foot.
      control: find.ancestor(
        of: find.byType(LedgerTextInput),
        matching: find.byType(Container),
      ),
      part: find.byType(LedgerField),
    ),
    'select in a field': (
      make: (wrong) => LedgerField(
        labelText: 'Size',
        errorText: wrong ? 'Choose a size' : null,
        child: LedgerSelect<int>(
          value: 1,
          onChanged: (_) {},
          items: const [
            LedgerSelectItem(value: 1, label: 'Small'),
            LedgerSelectItem(value: 2, label: 'Large'),
          ],
        ),
      ),
      control: find.byType(LedgerSelect<int>),
      part: find.byType(LedgerSelect<int>),
    ),
    'date picker in a field': (
      make: (wrong) => LedgerField(
        labelText: 'Starts',
        errorText: wrong ? 'Too early' : null,
        child: LedgerDatePicker(
          value: DateTime(2026, 6, 2),
          onChanged: (_) {},
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
        ),
      ),
      control: find.byType(LedgerDatePicker),
      part: find.byType(LedgerDatePicker),
    ),
  });
}
