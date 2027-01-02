// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => TermApp(home: home),
  fields: {
    'a fieldset': (error) =>
        TermFieldset(labelText: 'City', errorText: error, children: const []),
    'a checkbox group': (error) => TermCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) =>
        TermPasswordField(labelText: 'City', errorText: error),
    'a one-time code': (error) =>
        TermOtpField(onChanged: (_) {}, errorText: error),
    'a number field': (error) => TermNumberField(
      value: 2,
      onChanged: (_) {},
      semanticLabel: 'City',
      errorText: error,
    ),
    'a combobox': (error) => TermCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => TermTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => TermDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => TermDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => TermTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => TermTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => TermDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => TermSelect<String>(
      items: const [
        TermSelectItem(value: 'Lima', label: 'Lima'),
        TermSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => TermFileField(
      files: const ['Lima', 'Oslo'],
      onBrowse: null,
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        TermTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
  errorWidgets: {
    'a password field': (error) =>
        TermPasswordField(labelText: 'City', error: error),
    'a date picker': (error) => TermDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => TermDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a select': (error) => TermSelect<String>(
      items: const [
        TermSelectItem(value: 'Lima', label: 'Lima'),
        TermSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        TermTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
