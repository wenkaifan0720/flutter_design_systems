// Ledger 5.1.0: every part that takes a value can show an error of its own
// (decision 2 of the round-2 state audit), drawn as a field's error.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(ledgerLoadFonts);
  errorCases({
    'radio, isError': (
      make: (wrong) => LedgerRadio<int>(
        value: 1,
        groupValue: 2,
        onChanged: (_) {},
        isError: wrong,
      ),
      control: find.byType(LedgerRadio<int>),
      part: find.byType(LedgerRadio<int>),
    ),
    'date picker, errorText': (
      make: (wrong) => LedgerDatePicker(
        value: DateTime(2026, 6, 2),
        onChanged: (_) {},
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        errorText: wrong ? 'Too early' : null,
      ),
      control: find.byType(LedgerDatePicker),
      part: find.byType(LedgerDatePicker),
    ),
    'date picker inline, errorText': (
      make: (wrong) => LedgerDatePicker(
        value: DateTime(2026, 6, 2),
        onChanged: (_) {},
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        presentation: LedgerDatePickerPresentation.inline,
        errorText: wrong ? 'Too early' : null,
      ),
      control: find.byType(LedgerDatePicker),
      part: find.byType(LedgerDatePicker),
    ),
    'date range picker, errorText': (
      make: (wrong) => LedgerDateRangePicker(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        currentDate: DateTime(2026, 6, 2),
        onChanged: (_) {},
        errorText: wrong ? 'Pick at least two nights' : null,
      ),
      control: find.byType(LedgerDateRangePicker),
      part: find.byType(LedgerDateRangePicker),
    ),
    'file upload, errorText': (
      // A drop area fills the box it is given: one an app would give it.
      make: (wrong) => SizedBox(
        width: 360,
        height: 240,
        child: LedgerFileUpload(
          onPick: () {},
          labelText: 'Receipt',
          errorText: wrong ? 'Attach a receipt' : null,
        ),
      ),
      control: find.byType(LedgerFileUpload),
      part: find.byType(LedgerFileUpload),
    ),
  });
}
