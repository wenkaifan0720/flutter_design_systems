// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => MinimalApp(home: home),
  fields: {
    'a date range picker': (error) => MinimalDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => MinimalCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a multi select': (error) => MinimalMultiSelect<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => MinimalDatePicker(
      labelText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'a date and time picker': (error) => MinimalDateTimePicker(
      labelText: 'City',
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      errorText: error,
    ),
    'a fieldset': (error) => MinimalFieldset(
      labelText: 'City',
      errorText: error,
      children: const [],
    ),
    'a checkbox group': (error) => MinimalCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) =>
        MinimalFileUpload(title: 'City', errorText: error),
    'a row with a field': (error) =>
        MinimalInputRow(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a text field': (error) => MinimalTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => MinimalInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a password field': (error) => MinimalPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) =>
        MinimalInputOtp(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a phone field': (error) => MinimalPhoneField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => MinimalSelect<String>(
      labelText: 'City',
      value: null,
      options: const [
        MinimalSelectOption('Lima', 'Lima'),
        MinimalSelectOption('Oslo', 'Oslo'),
      ],
      onChanged: (_) {},
      errorText: error,
    ),
    'a radio group': (error) => MinimalRadioGroup<String>(
      options: const [
        MinimalRadioOption(value: 'Lima', label: Text('Lima')),
        MinimalRadioOption(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      errorText: error,
    ),
    'a number field': (error) => MinimalNumberField(
      value: 2,
      min: 2,
      max: 2,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text area': (error) =>
        MinimalTextArea(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a time picker': (error) => MinimalTimePicker(
      labelText: 'City',
      value: DateTime(2026),
      onChanged: (_) {},
      errorText: error,
    ),
    'a time range picker': (error) => MinimalTimeRangePicker(
      labelText: 'City',
      value: null,
      onChanged: (_) {},
      errorText: error,
    ),
  },
  errorWidgets: {
    'a text field': (error) =>
        MinimalTextField(labelText: 'City', error: error, onChanged: (_) {}),
    'a password field': (error) => MinimalPasswordField(
      labelText: 'City',
      error: error,
      onChanged: (_) {},
    ),
    'a text area': (error) =>
        MinimalTextArea(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
