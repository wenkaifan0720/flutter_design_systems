// Lacquer 5.1.0: every part that takes a value can show an error of its own
// (decision 2 of the round-2 state audit), drawn as a field's error.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'law_support.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(loadLacquerFonts);
  errorCases({
    'checkbox, isError': (
      make: (wrong) =>
          LacquerCheckbox(value: true, onChanged: (_) {}, isError: wrong),
      control: find.byType(LacquerCheckbox),
      part: find.byType(LacquerCheckbox),
    ),
    'radio, isError': (
      make: (wrong) => LacquerRadio<int>(
        value: 1,
        groupValue: 2,
        onChanged: (_) {},
        isError: wrong,
      ),
      control: find.byType(LacquerRadio<int>),
      part: find.byType(LacquerRadio<int>),
    ),
    'radio group, errorText': (
      make: (wrong) => LacquerRadioGroup<int>(
        options: const [1, 2],
        groupValue: null,
        labelOf: (v) => 'Plan $v',
        onChanged: (_) {},
        errorText: wrong ? 'Choose a plan' : null,
      ),
      control: find.byType(LacquerRadioIndicator),
      part: find.byType(LacquerRadioGroup<int>),
    ),
    'number field, errorText': (
      make: (wrong) => LacquerNumberField(
        value: 2,
        onChanged: (_) {},
        semanticLabel: 'Guests',
        errorText: wrong ? 'Four at most' : null,
      ),
      control: find.byType(LacquerWell),
      part: find.byType(LacquerNumberField),
    ),
    'time picker, errorText': (
      make: (wrong) => LacquerTimePicker(
        value: const LacquerTime(hour: 9, minute: 30),
        onChanged: (_) {},
        semanticLabel: 'Arrives',
        errorText: wrong ? 'Too late' : null,
      ),
      control: find.byType(LacquerTimePicker),
      part: find.byType(LacquerTimePicker),
    ),
  });
}
