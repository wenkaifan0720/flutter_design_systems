// Keycap 5.1.0: every part that takes a value can show an error of its own
// (decision 2 of the round-2 state audit), drawn as a text field's error.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

import 'support/error_parts.dart';

void main() {
  setUpAll(keycapLoadFonts);
  errorCases({
    'drop zone, errorText': (
      make: (wrong) => KeycapDropZone(
        label: const Text('Drop a receipt'),
        onPressed: () {},
        errorText: wrong ? 'Attach a receipt' : null,
      ),
      control: find.byType(KeycapWell),
      part: find.byType(KeycapDropZone),
    ),
    'checkbox, isError': (
      make: (wrong) =>
          KeycapCheckbox(value: true, onChanged: (_) {}, isError: wrong),
      control: find.byType(KeycapCheckbox),
      part: find.byType(KeycapCheckbox),
    ),
    'radio, isError': (
      make: (wrong) => KeycapRadio<int>(
        value: 1,
        groupValue: 2,
        onChanged: (_) {},
        isError: wrong,
      ),
      control: find.byType(KeycapRadio<int>),
      part: find.byType(KeycapRadio<int>),
    ),
    'radio group, errorText': (
      make: (wrong) => KeycapRadioGroup<int>(
        options: const [1, 2],
        groupValue: null,
        labelOf: (v) => 'Plan $v',
        onChanged: (_) {},
        errorText: wrong ? 'Choose a plan' : null,
      ),
      control: find.byType(KeycapToggleKey),
      part: find.byType(KeycapRadioGroup<int>),
    ),
    'stepper, errorText': (
      make: (wrong) => KeycapStepper(
        value: 2,
        onChanged: (_) {},
        semanticLabel: 'Guests',
        errorText: wrong ? 'Four at most' : null,
      ),
      control: find.byType(KeycapWell),
      part: find.byType(KeycapStepper),
    ),
  });
}
