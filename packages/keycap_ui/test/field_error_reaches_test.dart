// A KeycapField in error passes it to the part inside it (S2 of the round-2
// state audit): a key in danger-tinted plastic, a well with its message, icon
// and lamp, heard as invalid. No rim or ring is drawn.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(keycapLoadFonts);
  errorCases({
    'drop zone in a field': (
      make: (wrong) => KeycapField(
        labelText: 'Receipt',
        errorText: wrong ? 'Attach a receipt' : null,
        mergeSemantics: false,
        child: KeycapDropZone(
          label: const Text('Drop a receipt'),
          onPressed: () {},
        ),
      ),
      control: find.byType(KeycapWell),
      part: find.byType(KeycapDropZone),
    ),
    'checkbox in a field': (
      make: (wrong) => KeycapField(
        labelText: 'Terms',
        errorText: wrong ? 'Accept the terms' : null,
        child: KeycapCheckbox(value: false, onChanged: (_) {}),
      ),
      control: find.byType(KeycapCheckbox),
      part: find.byType(KeycapCheckbox),
    ),
    'radio group in a field': (
      make: (wrong) => KeycapField(
        labelText: 'Plan',
        errorText: wrong ? 'Choose a plan' : null,
        mergeSemantics: false,
        child: KeycapRadioGroup<int>(
          options: const [1, 2],
          groupValue: null,
          labelOf: (v) => 'Plan $v',
          onChanged: (_) {},
        ),
      ),
      control: find.byType(KeycapToggleKey),
      part: find.byType(KeycapRadioGroup<int>),
    ),
    'stepper in a field': (
      make: (wrong) => KeycapField(
        labelText: 'Guests',
        errorText: wrong ? 'Four at most' : null,
        child: KeycapStepper(value: 2, onChanged: (_) {}),
      ),
      control: find.byType(KeycapWell),
      part: find.byType(KeycapStepper),
    ),
    'text field in a field': (
      make: (wrong) => KeycapField(
        labelText: 'Name',
        errorText: wrong ? 'Enter a name' : null,
        child: const KeycapTextField(),
      ),
      control: find.byType(KeycapWell),
      part: find.byType(KeycapTextField),
    ),
    'select in a field': (
      make: (wrong) => KeycapField(
        labelText: 'Size',
        errorText: wrong ? 'Choose a size' : null,
        child: KeycapSelect<int>(
          value: 1,
          onChanged: (_) {},
          items: const [
            KeycapSelectItem(value: 1, label: Text('Small')),
            KeycapSelectItem(value: 2, label: Text('Large')),
          ],
        ),
      ),
      control: find.byType(KeycapSelect<int>),
      part: find.byType(KeycapSelect<int>),
    ),
    'date picker in a field': (
      make: (wrong) => KeycapField(
        labelText: 'Starts',
        errorText: wrong ? 'Too early' : null,
        child: KeycapDatePicker(
          value: DateTime(2026, 6, 2),
          onChanged: (_) {},
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
        ),
      ),
      control: find.byType(KeycapDatePicker),
      part: find.byType(KeycapDatePicker),
    ),
    'combobox in a field': (
      make: (wrong) => KeycapField(
        labelText: 'City',
        errorText: wrong ? 'Choose a city' : null,
        child: const KeycapCombobox<String>(options: ['Lisbon', 'Porto']),
      ),
      control: find.byType(KeycapCombobox<String>),
      part: find.byType(KeycapCombobox<String>),
    ),
  });
}
