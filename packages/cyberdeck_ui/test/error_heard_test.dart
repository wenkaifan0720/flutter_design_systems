// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => CyberdeckApp(home: home),
  fields: {
    'a checkbox group': (error) => CyberdeckCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => CyberdeckRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a time range picker': (error) => CyberdeckTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => CyberdeckDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) => CyberdeckPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => CyberdeckInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a number field': (error) => CyberdeckNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => CyberdeckSelect<String>(
      items: const [
        CyberdeckSelectItem(value: 'Lima', label: Text('Lima')),
        CyberdeckSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => CyberdeckCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => CyberdeckTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => CyberdeckFileUpload(
      title: const SizedBox(width: 40, height: 40),
      buttonLabel: const Text('City'),
      errorText: error,
    ),
    'a date picker': (error) => CyberdeckDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => CyberdeckDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => CyberdeckTimePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) => CyberdeckTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
  },
  errorWidgets: {
    'a form field': (error) => CyberdeckFormField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a date and time picker': (error) => CyberdeckDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a password field': (error) => CyberdeckPasswordField(
      labelText: 'City',
      error: error,
      onChanged: (_) {},
    ),
    'an input group': (error) =>
        CyberdeckInputGroup(labelText: 'City', error: error, onChanged: (_) {}),
    'a select': (error) => CyberdeckSelect<String>(
      items: const [
        CyberdeckSelectItem(value: 'Lima', label: Text('Lima')),
        CyberdeckSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a date picker': (error) => CyberdeckDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        CyberdeckTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
