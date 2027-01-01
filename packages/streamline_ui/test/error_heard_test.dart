// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => StreamlineApp(home: home),
  fields: {
    'a date picker': (error) => StreamlineDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      label: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => StreamlineDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      label: 'City',
      errorText: error,
    ),
    'a time picker': (error) => StreamlineTimePicker(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => StreamlineTimeRangePicker(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => StreamlineDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      label: 'City',
      errorText: error,
    ),
    'a time field': (error) => StreamlineTimeField(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a date field': (error) => StreamlineDateField(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a password field': (error) => StreamlinePasswordField(
      label: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a number field': (error) => StreamlineNumberField(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a one-time code': (error) =>
        StreamlineOtpField(onChanged: (_) {}, label: 'City', errorText: error),
    'a combobox': (error) => StreamlineCombobox<String>(
      options: const ['Lima', 'Oslo'],
      displayStringForOption: (o) => o,
      onSelected: (_) {},
      label: 'City',
      errorText: error,
    ),
    'an input group': (error) => StreamlineInputGroup(
      label: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a text field': (error) =>
        StreamlineTextField(label: 'City', errorText: error, onChanged: (_) {}),
    'a tag input': (error) => StreamlineTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a file upload': (error) => StreamlineFileUpload(
      onPressed: () {},
      buttonLabel: 'City',
      label: 'City',
      errorText: error,
    ),
    'a checkbox group': (error) => StreamlineCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      value: const {'Lima'},
      onChanged: (_) {},
      errorText: error,
    ),
    'a radio group': (error) => StreamlineRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      groupValue: null,
      onChanged: (_) {},
      errorText: error,
    ),
    'a select': (error) => StreamlineSelect<String>(
      items: const [
        StreamlineSelectItem(value: 'Lima', label: 'Lima'),
        StreamlineSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a multi select': (error) => StreamlineMultiSelect<String>(
      items: const [
        StreamlineSelectItem(value: 'Lima', label: 'Lima'),
        StreamlineSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      values: const {'Lima'},
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
  },
);
