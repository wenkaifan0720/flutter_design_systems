// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => ExpressiveApp(home: home),
  fields: {
    'a fieldset': (error) => ExpressiveFieldset(
      labelText: 'City',
      errorText: error,
      children: const [],
    ),
    'a checkbox group': (error) => ExpressiveCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => ExpressiveFileUpload(
      labelText: 'City',
      onBrowse: null,
      errorText: error,
    ),
    'a date picker': (error) =>
        ExpressiveDatePicker(onChanged: (_) {}, errorText: error),
    'a date and time picker': (error) => ExpressiveDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      label: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => ExpressiveTimeRangePicker(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a phone field': (error) => ExpressivePhoneField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a money field': (error) => ExpressiveMoneyField(
      value: null,
      currencies: const ['EUR', 'USD'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => ExpressiveSelect<String>(
      options: const [
        ExpressiveSelectOption('Lima', 'Lima'),
        ExpressiveSelectOption('Oslo', 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => ExpressiveCombobox<String>(
      options: const [
        ExpressiveSelectOption('Lima', 'Lima'),
        ExpressiveSelectOption('Oslo', 'Oslo'),
      ],
      onSelected: (_) {},
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => ExpressiveRadioGroup<String>(
      options: const [
        ExpressiveRadioOption(value: 'Lima', label: Text('Lima')),
        ExpressiveRadioOption(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      errorText: error,
    ),
    'a number field': (error) => ExpressiveNumberField(
      value: 2,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) => ExpressiveTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a text area': (error) => ExpressiveTextArea(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) =>
        ExpressiveInputOtp(errorText: error, onChanged: (_) {}),
    'a password field': (error) => ExpressivePasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
  },
  errorWidgets: {
    'a text field': (error) =>
        ExpressiveTextField(labelText: 'City', error: error, onChanged: (_) {}),
    'a text area': (error) =>
        ExpressiveTextArea(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
