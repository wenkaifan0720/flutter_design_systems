// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => SketchApp(home: home),
  fields: {
    'a radio group': (error) => SketchRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a password field': (error) => SketchPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => SketchInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) =>
        SketchOtpField(onChanged: (_) {}, errorText: error),
    'a number field': (error) => SketchNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => SketchSelect<String>(
      items: const [
        SketchSelectItem(value: 'Lima', label: 'Lima'),
        SketchSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => SketchCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => SketchTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => SketchFileUpload(
      onPressed: () {},
      buttonLabel: const Text('City'),
      labelText: 'City',
      errorText: error,
    ),
    'a fieldset': (error) =>
        SketchFieldset(labelText: 'City', errorText: error, children: const []),
    'a checkbox group': (error) => SketchCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => SketchDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => SketchDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => SketchTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => SketchTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => SketchDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        SketchTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
  errorWidgets: {
    'a form field': (error) => SketchField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a radio group': (error) => SketchRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      error: error,
    ),
    'a password field': (error) =>
        SketchPasswordField(labelText: 'City', error: error, onChanged: (_) {}),
    'an input group': (error) =>
        SketchInputGroup(labelText: 'City', error: error, onChanged: (_) {}),
    'a one-time code': (error) =>
        SketchOtpField(onChanged: (_) {}, error: error),
    'a number field': (error) => SketchNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a select': (error) => SketchSelect<String>(
      items: const [
        SketchSelectItem(value: 'Lima', label: 'Lima'),
        SketchSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a combobox': (error) => SketchCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a tag input': (error) => SketchTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a file upload': (error) => SketchFileUpload(
      onPressed: () {},
      buttonLabel: const Text('City'),
      labelText: 'City',
      error: error,
    ),
    'a date picker': (error) => SketchDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => SketchDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a time field': (error) => SketchTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        SketchTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
