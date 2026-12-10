// Material Expressive 5.1.0: every part that takes a value can show an error
// of its own (decision 2 of the round-2 state audit).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(expressiveLoadFonts);
  late ExpressiveTimePickerController time;
  setUpAll(() => time = ExpressiveTimePickerController(hour: 9, minute: 30));
  tearDownAll(() => time.dispose());
  errorCases({
    'radio, isError': (
      make: (wrong) =>
          ExpressiveRadio(selected: false, onPressed: () {}, isError: wrong),
      control: find.byType(ExpressiveRadio),
      part: find.byType(ExpressiveRadio),
    ),
    'radio group, errorText': (
      make: (wrong) => ExpressiveRadioGroup<int>(
        value: null,
        onChanged: (_) {},
        errorText: wrong ? 'Choose a plan' : null,
        options: const [
          ExpressiveRadioOption(value: 1, label: Text('Monthly')),
          ExpressiveRadioOption(value: 2, label: Text('Yearly')),
        ],
      ),
      control: find.byType(ExpressiveRadio),
      part: find.byType(ExpressiveRadioGroup<int>),
    ),
    'number field, errorText': (
      make: (wrong) => ExpressiveNumberField(
        value: 2,
        onChanged: (_) {},
        errorText: wrong ? 'Four at most' : null,
      ),
      control: find.byType(ExpressiveNumberField),
      part: find.byType(ExpressiveNumberField),
    ),
    'docked date picker, errorText': (
      make: (wrong) => ExpressiveDockedDatePicker(
        value: DateTime(2026, 6, 2),
        onChanged: (_) {},
        errorText: wrong ? 'Too early' : null,
      ),
      control: find.byType(ExpressiveTextField),
      part: find.byType(ExpressiveDockedDatePicker),
    ),
    'date picker, errorText': (
      make: (wrong) => ExpressiveDatePicker(
        selected: DateTime(2026, 6, 2),
        onChanged: (_) {},
        currentDate: DateTime(2026, 6, 2),
        errorText: wrong ? 'Too early' : null,
      ),
      control: find.byType(ExpressiveDatePicker),
      part: find.byType(ExpressiveDatePicker),
    ),
    'date range picker, errorText': (
      make: (wrong) => ExpressiveDateRangePicker(
        onChanged: (_, _) {},
        currentDate: DateTime(2026, 6, 2),
        errorText: wrong ? 'Pick at least two nights' : null,
      ),
      control: find.byType(ExpressiveDateRangePicker),
      part: find.byType(ExpressiveDateRangePicker),
    ),
    'time picker, errorText': (
      make: (wrong) => ExpressiveTimePicker(
        controller: time,
        errorText: wrong ? 'Too late' : null,
      ),
      control: find.byType(ExpressiveTimePicker),
      part: find.byType(ExpressiveTimePicker),
    ),
  });
}
