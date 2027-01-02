// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => NothingApp(home: home),
  fields: {
    'a checkbox group': (error) => NothingCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      value: const {'Lima'},
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => NothingRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => NothingCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => NothingDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => NothingTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => NothingTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => NothingDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => NothingDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => NothingDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => NothingFileUpload(
      onPressed: () {},
      buttonLabel: 'City',
      labelText: 'City',
      errorText: error,
    ),
    'a number field': (error) => NothingNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a one-time code': (error) =>
        NothingOtpField(onChanged: (_) {}, labelText: 'City', errorText: error),
    'a password field': (error) => NothingPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a select': (error) => NothingSelect<String>(
      items: const [
        NothingSelectItem(value: 'Lima', label: 'Lima'),
        NothingSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => NothingTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) => NothingTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
  },
);
