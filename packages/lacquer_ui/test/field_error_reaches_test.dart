// A LacquerField in error passes it to the part inside it (S2 of the round-2
// state audit): a bezel or well border in the danger lacquer, or the seal at
// a well's end, as the text field shows it; heard as invalid.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'law_support.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(loadLacquerFonts);
  errorCases({
    'checkbox in a field': (
      make: (wrong) => LacquerField(
        labelText: 'Terms',
        errorText: wrong ? 'Accept the terms' : null,
        child: LacquerCheckbox(value: false, onChanged: (_) {}),
      ),
      control: find.byType(LacquerCheckbox),
      part: find.byType(LacquerCheckbox),
    ),
    'radio group in a field': (
      make: (wrong) => LacquerField(
        labelText: 'Plan',
        errorText: wrong ? 'Choose a plan' : null,
        mergeSemantics: false,
        child: LacquerRadioGroup<int>(
          options: const [1, 2],
          groupValue: null,
          labelOf: (v) => 'Plan $v',
          onChanged: (_) {},
        ),
      ),
      control: find.byType(LacquerRadioIndicator),
      part: find.byType(LacquerRadioGroup<int>),
    ),
    'number field in a field': (
      make: (wrong) => LacquerField(
        labelText: 'Guests',
        errorText: wrong ? 'Four at most' : null,
        child: LacquerNumberField(value: 2, onChanged: (_) {}),
      ),
      control: find.byType(LacquerWell),
      part: find.byType(LacquerNumberField),
    ),
    'select in a field': (
      make: (wrong) => LacquerField(
        labelText: 'Size',
        errorText: wrong ? 'Choose a size' : null,
        child: LacquerSelect<int>(
          value: 1,
          onChanged: (_) {},
          items: const [
            LacquerSelectItem(value: 1, label: Text('Small')),
            LacquerSelectItem(value: 2, label: Text('Large')),
          ],
        ),
      ),
      control: find.byType(LacquerWell),
      part: find.byType(LacquerSelect<int>),
    ),
    'date picker in a field': (
      make: (wrong) => LacquerField(
        labelText: 'Starts',
        errorText: wrong ? 'Too early' : null,
        child: LacquerDatePicker(
          value: DateTime(2026, 6, 2),
          onChanged: (_) {},
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
        ),
      ),
      control: find.byType(LacquerWell),
      part: find.byType(LacquerDatePicker),
    ),
    'combobox in a field': (
      make: (wrong) => LacquerField(
        labelText: 'City',
        errorText: wrong ? 'Choose a city' : null,
        child: const LacquerCombobox<String>(options: ['Lisbon', 'Porto']),
      ),
      control: find.byType(LacquerWell),
      part: find.byType(LacquerCombobox<String>),
    ),
    'time picker in a field': (
      make: (wrong) => LacquerField(
        labelText: 'Arrives',
        errorText: wrong ? 'Too late' : null,
        child: LacquerTimePicker(
          value: const LacquerTime(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
      ),
      control: find.byType(LacquerTimePicker),
      part: find.byType(LacquerTimePicker),
    ),
  });
}
