// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => BrutalApp(home: home),
  fields: {
    'a checkbox group': (error) => BrutalCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a number field': (error) =>
        BrutalStepper(value: 2, onChanged: (_) {}, errorText: error),
    'a time range picker': (error) => BrutalTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => BrutalDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) => BrutalPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => BrutalInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) =>
        BrutalCodeField(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a combobox': (error) => BrutalCombobox<String>(
      displayStringForOption: (o) => o,
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => BrutalTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      displayStringForOption: (o) => o,
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => BrutalDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => BrutalDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => BrutalTimePicker(
      value: const BrutalTime(hour: 9, minute: 30),
      onChanged: (_) {},
      errorText: error,
    ),
    'a select': (error) => BrutalSelect<String>(
      items: const [
        BrutalSelectItem(value: 'Lima', label: Text('Lima')),
        BrutalSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) =>
        BrutalFileDrop(onChoose: null, labelText: 'City', errorText: error),
    'a text field': (error) =>
        BrutalTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
  errorWidgets: {
    'a form field': (error) => BrutalFormField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a date and time picker': (error) => BrutalDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a combobox': (error) => BrutalCombobox<String>(
      displayStringForOption: (o) => o,
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a date picker': (error) => BrutalDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => BrutalDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a select': (error) => BrutalSelect<String>(
      items: const [
        BrutalSelectItem(value: 'Lima', label: Text('Lima')),
        BrutalSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        BrutalTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
