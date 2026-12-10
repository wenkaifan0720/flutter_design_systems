// A NeumorphicFormField in error passes it to the control inside it (S2 of the
// round-2 state audit): the control is in its error state and heard as
// invalid.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';
import 'support/error_parts.dart';

void main() {
  setUpAll(loadNeumorphicFonts);
  errorCases({
    'checkbox in a form field': (
      make: (wrong) => NeumorphicFormField(
        labelText: 'Terms',
        errorText: wrong ? 'Accept the terms' : null,
        child: NeumorphicCheckbox(
          value: false,
          semanticLabel: 'Accept',
          onChanged: (_) {},
        ),
      ),
      control: find.byType(NeumorphicCheckbox),
      part: find.byType(NeumorphicCheckbox),
    ),
    'radio group in a form field': (
      make: (wrong) => NeumorphicFormField(
        labelText: 'Plan',
        errorText: wrong ? 'Choose a plan' : null,
        group: true,
        child: NeumorphicRadioGroup<int>(
          semanticLabel: 'Plan',
          onChanged: (_) {},
          options: const [
            NeumorphicRadio(1, label: Text('Monthly')),
            NeumorphicRadio(2, label: Text('Yearly')),
          ],
        ),
      ),
      control: find.byType(NeumorphicRadioGroup<int>),
      part: find.byType(NeumorphicRadioGroup<int>),
    ),
    // The look draws no failure on a field's well (its mark leads the words under it), so an app's outline shows the
    // field's error state: in the look's failure ink, as on a field with an error of its own.
    'outlined text field in a form field': (
      make: (wrong) => NeumorphicFormField(
        labelText: 'Name',
        errorText: wrong ? 'Enter a name' : null,
        child: const NeumorphicTextField(
          style: NeumorphicStyle(
            sideColor: WidgetStatePropertyAll(Color(0xFF8A8A8A)),
          ),
        ),
      ),
      control: find.byType(NeumorphicFieldBox),
      part: find.byType(NeumorphicTextField),
    ),
    'outlined select field in a form field': (
      make: (wrong) => NeumorphicFormField(
        labelText: 'Size',
        errorText: wrong ? 'Choose a size' : null,
        child: NeumorphicSelectField(
          value: const Text('Small'),
          onPressed: () {},
          style: const NeumorphicStyle(
            sideColor: WidgetStatePropertyAll(Color(0xFF8A8A8A)),
          ),
        ),
      ),
      control: find.byType(NeumorphicFieldBox),
      part: find.byType(NeumorphicSelectField),
    ),
  });
}
