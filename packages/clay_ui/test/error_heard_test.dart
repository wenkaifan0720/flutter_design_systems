// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => ClayApp(home: home),
  fields: {
    'a checkbox group': (error) => ClayCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => ClayTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => ClayDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a text area': (error) =>
        ClayTextArea(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a password field': (error) => ClayPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) =>
        ClayInputGroup(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a number field': (error) =>
        ClayNumberField(value: null, onChanged: (_) {}, errorText: error),
    'a combobox': (error) => ClayCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => ClayTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => ClayDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => ClayDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => ClayTimePicker(
      value: const ClayTime(hour: 9, minute: 30),
      onChanged: (_) {},
      errorText: error,
    ),
    'a time field': (error) => ClayTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => ClaySelect<String>(
      items: const [
        ClaySelectItem(value: 'Lima', label: Text('Lima')),
        ClaySelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) =>
        ClayFileDrop(onChoose: null, labelText: 'City', errorText: error),
    'a text field': (error) =>
        ClayTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
  errorWidgets: {
    'a form field': (error) => ClayFormField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a date and time picker': (error) => ClayDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a text area': (error) =>
        ClayTextArea(labelText: 'City', error: error, onChanged: (_) {}),
    'a password field': (error) =>
        ClayPasswordField(labelText: 'City', error: error, onChanged: (_) {}),
    'an input group': (error) =>
        ClayInputGroup(labelText: 'City', error: error, onChanged: (_) {}),
    'a combobox': (error) => ClayCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a tag input': (error) => ClayTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a date picker': (error) => ClayDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => ClayDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a time field': (error) => ClayTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a select': (error) => ClaySelect<String>(
      items: const [
        ClaySelectItem(value: 'Lima', label: Text('Lima')),
        ClaySelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        ClayTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
