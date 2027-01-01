// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => WeApp(home: home),
  fields: {
    'a checkbox group': (error) => WeCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      value: const {'Lima'},
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => WeRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => WeCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => WeDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => WeTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => WeTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => WeDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => WeDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => WeDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => WeFileUpload(
      onPressed: () {},
      buttonLabel: 'City',
      labelText: 'City',
      errorText: error,
    ),
    'a number field': (error) => WeNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a one-time code': (error) =>
        WeOtpField(onChanged: (_) {}, labelText: 'City', errorText: error),
    'a password field': (error) =>
        WePasswordField(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a select': (error) => WeSelect<String>(
      items: const [
        WeSelectItem(value: 'Lima', label: 'Lima'),
        WeSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => WeTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        WeTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
);
