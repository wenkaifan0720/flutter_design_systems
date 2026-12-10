// Neumorphism 5.1.0: every part that takes a value can show an error of its
// own (decision 2 of the round-2 state audit).
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';
import 'support/error_parts.dart';

void main() {
  setUpAll(loadNeumorphicFonts);
  errorCases({
    'checkbox, isError': (
      make: (wrong) => NeumorphicCheckbox(
        value: false,
        semanticLabel: 'Accept',
        onChanged: (_) {},
        isError: wrong,
      ),
      control: find.byType(NeumorphicCheckbox),
      part: find.byType(NeumorphicCheckbox),
    ),
    'radio group, errorText': (
      make: (wrong) => NeumorphicRadioGroup<int>(
        semanticLabel: 'Plan',
        onChanged: (_) {},
        errorText: wrong ? 'Choose a plan' : null,
        options: const [
          NeumorphicRadio(1, label: Text('Monthly')),
          NeumorphicRadio(2, label: Text('Yearly')),
        ],
      ),
      control: find.byType(NeumorphicRadioGroup<int>),
      part: find.byType(NeumorphicRadioGroup<int>),
    ),
    'number field, errorText': (
      make: (wrong) => NeumorphicNumberField(
        value: 2,
        onChanged: (_) {},
        labelText: 'Guests',
        errorText: wrong ? 'Four at most' : null,
      ),
      control: find.byType(NeumorphicNumberField),
      part: find.byType(NeumorphicNumberField),
    ),
    'select field, errorText': (
      make: (wrong) => NeumorphicSelectField(
        value: const Text('Small'),
        onPressed: () {},
        errorText: wrong ? 'Choose a size' : null,
      ),
      control: find.byType(NeumorphicSelectField),
      part: find.byType(NeumorphicSelectField),
    ),
    'date picker, errorText': (
      make: (wrong) => NeumorphicDatePicker(
        value: DateTime(2026, 6, 2),
        currentDate: DateTime(2026, 6, 2),
        onChanged: (_) {},
        errorText: wrong ? 'Too early' : null,
      ),
      control: find.byType(NeumorphicDatePicker),
      part: find.byType(NeumorphicDatePicker),
    ),
    'date range picker, errorText': (
      make: (wrong) => NeumorphicDateRangePicker(
        firstDate: DateTime(2026),
        lastDate: DateTime(2026, 12, 31),
        onChanged: (_) {},
        errorText: wrong ? 'Pick at least two nights' : null,
      ),
      control: find.byType(NeumorphicDateRangePicker),
      part: find.byType(NeumorphicDateRangePicker),
    ),
    'time picker, errorText': (
      make: (wrong) => NeumorphicTimePicker(
        value: const NeumorphicTime(9, 30),
        onChanged: (_) {},
        errorText: wrong ? 'Pick a time between 9:00 and 17:00' : null,
      ),
      control: find.byType(NeumorphicTimePicker),
      part: find.byType(NeumorphicTimePicker),
    ),
    'file upload, errorText': (
      // A drop area fills the box it is given: one an app would give it.
      make: (wrong) => SizedBox(
        height: 240,
        child: NeumorphicFileUpload(
          onPressed: () {},
          errorText: wrong ? 'Attach a receipt' : null,
        ),
      ),
      control: find.byType(NeumorphicFileUpload),
      part: find.byType(NeumorphicFileUpload),
    ),
  });
}
