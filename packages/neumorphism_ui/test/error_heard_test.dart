// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:ui_core/ui_core.dart' show RawButton;
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => NeumorphicApp(home: home),
  fields: {
    'a date range picker': (error) => NeumorphicDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2028),
      onChanged: (_) {},
      errorText: error,
    ),
    'a text field': (error) => NeumorphicTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a number field': (error) => NeumorphicNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a search field': (error) => NeumorphicSearchField(
      hintText: 'City',
      labelText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'a text area': (error) => NeumorphicTextArea(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) => NeumorphicInputOtp(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a select': (error) => NeumorphicSelect<String>(
      options: const [
        NeumorphicMenuItem('Lima', label: Text('Lima')),
        NeumorphicMenuItem('Oslo', label: Text('Oslo')),
      ],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => NeumorphicRadioGroup<String>(
      semanticLabel: 'City',
      options: const [
        NeumorphicRadio('Lima', label: Text('Lima')),
        NeumorphicRadio('Oslo', label: Text('Oslo')),
      ],
      onChanged: (_) {},
      errorText: error,
    ),
    'a file upload': (error) => NeumorphicFileUpload(errorText: error),
    'a password field': (error) => NeumorphicPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => NeumorphicInputGroup(
      labelText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'a combobox': (error) => NeumorphicCombobox<String>(
      options: const ['Lima', 'Oslo'],
      labelText: 'City',
      onSelected: (_) {},
      errorText: error,
    ),
    'a multi select': (error) => NeumorphicMultiSelect<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a fieldset': (error) => NeumorphicFieldset(
      labelText: 'City',
      errorText: error,
      children: const [],
    ),
    'a checkbox group': (error) => NeumorphicCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => NeumorphicDateField(
      labelText: 'City',
      value: null,
      onChanged: (_) {},
      errorText: error,
    ),
    'a date picker': (error) =>
        NeumorphicDatePicker(onChanged: (_) {}, errorText: error),
    'a time picker': (error) =>
        NeumorphicTimePicker(onChanged: (_) {}, errorText: error),
    'a time range picker': (error) => NeumorphicTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => NeumorphicDateTimePicker(
      labelText: 'City',
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      errorText: error,
    ),
  },
  errorWidgets: {
    'a form field': (error) => NeumorphicFormField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a text field': (error) =>
        NeumorphicTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
