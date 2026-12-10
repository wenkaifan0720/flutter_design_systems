// An ExpressiveFormField in error passes it to the control inside it (S2 of
// the round-2 state audit): the control takes the error colour and is heard
// as invalid.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(expressiveLoadFonts);
  errorCases({
    'checkbox in a form field': (
      make: (wrong) => ExpressiveFormField(
        labelText: 'Terms',
        errorText: wrong ? 'Accept the terms' : null,
        child: ExpressiveCheckbox(value: false, onChanged: (_) {}),
      ),
      control: find.byType(ExpressiveCheckbox),
      part: find.byType(ExpressiveCheckbox),
    ),
    'radio group in a form field': (
      make: (wrong) => ExpressiveFormField(
        labelText: 'Plan',
        errorText: wrong ? 'Choose a plan' : null,
        group: true,
        child: ExpressiveRadioGroup<int>(
          value: null,
          onChanged: (_) {},
          options: const [
            ExpressiveRadioOption(value: 1, label: Text('Monthly')),
            ExpressiveRadioOption(value: 2, label: Text('Yearly')),
          ],
        ),
      ),
      control: find.byType(ExpressiveRadio),
      part: find.byType(ExpressiveRadioGroup<int>),
    ),
    'number field in a form field': (
      make: (wrong) => ExpressiveFormField(
        labelText: 'Guests',
        errorText: wrong ? 'Four at most' : null,
        child: ExpressiveNumberField(value: 2, onChanged: (_) {}),
      ),
      control: find.byType(ExpressiveNumberField),
      part: find.byType(ExpressiveNumberField),
    ),
    'text field in a form field': (
      make: (wrong) => ExpressiveFormField(
        labelText: 'Name',
        errorText: wrong ? 'Enter a name' : null,
        child: const ExpressiveTextField(),
      ),
      control: find.byType(ExpressiveTextField),
      part: find.byType(ExpressiveTextField),
    ),
    'select in a form field': (
      make: (wrong) => ExpressiveFormField(
        labelText: 'Size',
        errorText: wrong ? 'Choose a size' : null,
        child: ExpressiveSelect<int>(
          value: 1,
          onChanged: (_) {},
          options: const [
            ExpressiveSelectOption(1, 'Small'),
            ExpressiveSelectOption(2, 'Large'),
          ],
        ),
      ),
      control: find.byType(ExpressiveSelect<int>),
      part: find.byType(ExpressiveSelect<int>),
    ),
    'docked date picker in a form field': (
      make: (wrong) => ExpressiveFormField(
        labelText: 'Starts',
        errorText: wrong ? 'Too early' : null,
        child: ExpressiveDockedDatePicker(
          value: DateTime(2026, 6, 2),
          onChanged: (_) {},
        ),
      ),
      control: find.byType(ExpressiveTextField),
      part: find.byType(ExpressiveDockedDatePicker),
    ),
  });
}
