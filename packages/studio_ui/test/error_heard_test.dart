// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => StudioApp(home: home),
  fields: {
    'a radio group': (error) => StudioRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      value: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a password field': (error) => StudioPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => StudioInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) =>
        StudioCodeField(onChanged: (_) {}, labelText: 'City', errorText: error),
    'a number field': (error) =>
        StudioStepper(value: 2, onChanged: (_) {}, errorText: error),
    'a combobox': (error) => StudioCombobox<String>(
      labelOf: (o) => o,
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => StudioTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelOf: (o) => o,
      labelText: 'City',
      errorText: error,
    ),
    'a fieldset': (error) =>
        StudioFieldset(labelText: 'City', errorText: error, children: const []),
    'a checkbox group': (error) => StudioCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => StudioTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => StudioDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => StudioDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => StudioDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => StudioTimePicker(
      value: const StudioTime(hour: 9, minute: 30),
      onChanged: (_) {},
      errorText: error,
    ),
    'a file upload': (error) =>
        StudioFileDrop(onChoose: null, labelText: 'City', errorText: error),
    'a select': (error) => StudioSelect<String>(
      items: const [
        StudioSelectItem(value: 'Lima', label: 'Lima'),
        StudioSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        StudioTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
  errorWidgets: {
    'a form field': (error) => StudioFormField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a radio group': (error) => StudioRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      value: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      error: error,
    ),
    'a password field': (error) =>
        StudioPasswordField(labelText: 'City', error: error, onChanged: (_) {}),
    'an input group': (error) =>
        StudioInputGroup(labelText: 'City', error: error, onChanged: (_) {}),
    'a one-time code': (error) =>
        StudioCodeField(onChanged: (_) {}, labelText: 'City', error: error),
    'a number field': (error) =>
        StudioStepper(value: 2, onChanged: (_) {}, error: error),
    'a combobox': (error) => StudioCombobox<String>(
      labelOf: (o) => o,
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a tag input': (error) => StudioTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelOf: (o) => o,
      labelText: 'City',
      error: error,
    ),
    'a date picker': (error) => StudioDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => StudioDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a time picker': (error) => StudioTimePicker(
      value: const StudioTime(hour: 9, minute: 30),
      onChanged: (_) {},
      error: error,
    ),
    'a file upload': (error) =>
        StudioFileDrop(onChoose: null, labelText: 'City', error: error),
    'a select': (error) => StudioSelect<String>(
      items: const [
        StudioSelectItem(value: 'Lima', label: 'Lima'),
        StudioSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        StudioTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
