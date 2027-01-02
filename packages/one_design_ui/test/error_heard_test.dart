// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => OneApp(home: home),
  fields: {
    'a checkbox group': (error) => OneCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      value: const {'Lima'},
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => OneRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => OneCombobox<String>(
      options: const ['Lima', 'Oslo'],
      displayStringForOption: (o) => o,
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => OneDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => OneTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => OneTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => OneDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => OneDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => OneDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => OneFileUpload(
      onPressed: () {},
      buttonLabel: 'City',
      labelText: 'City',
      errorText: error,
    ),
    'a number field': (error) => OneNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a one-time code': (error) =>
        OneOtpField(onChanged: (_) {}, labelText: 'City', errorText: error),
    'a password field': (error) => OnePasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a select': (error) => OneSelect<String>(
      items: const [
        OneSelectItem(value: 'Lima', label: 'Lima'),
        OneSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => OneTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        OneTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
);
