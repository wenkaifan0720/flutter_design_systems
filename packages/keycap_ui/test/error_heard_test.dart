// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => KeycapApp(home: home),
  fields: {
    'a radio group': (error) => KeycapRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a date picker': (error) => KeycapDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => KeycapDateField(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => KeycapTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => KeycapDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => KeycapDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => KeycapTimePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) => KeycapPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => KeycapInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a number field': (error) =>
        KeycapStepper(value: null, onChanged: (_) {}, errorText: error),
    'a fieldset': (error) =>
        KeycapFieldset(labelText: 'City', errorText: error, children: const []),
    'a checkbox group': (error) => KeycapCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => KeycapCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => KeycapTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => KeycapDropZone(
      label: const Text('City'),
      onPressed: () {},
      errorText: error,
    ),
    'a select': (error) => KeycapSelect<String>(
      items: const [
        KeycapSelectItem(value: 'Lima', label: Text('Lima')),
        KeycapSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        KeycapTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
  errorWidgets: {
    'a form field': (error) => KeycapField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a date picker': (error) => KeycapDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date field': (error) => KeycapDateField(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => KeycapDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a time picker': (error) => KeycapTimePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a password field': (error) =>
        KeycapPasswordField(labelText: 'City', error: error, onChanged: (_) {}),
    'an input group': (error) =>
        KeycapInputGroup(labelText: 'City', error: error, onChanged: (_) {}),
    'a combobox': (error) => KeycapCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a tag input': (error) => KeycapTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a select': (error) => KeycapSelect<String>(
      items: const [
        KeycapSelectItem(value: 'Lima', label: Text('Lima')),
        KeycapSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        KeycapTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
