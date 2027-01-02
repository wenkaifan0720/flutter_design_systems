// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => ComicApp(home: home),
  fields: {
    'a text field': (error) =>
        ComicTextField(onChanged: (_) {}, labelText: 'City', errorText: error),
    'a number field': (error) =>
        ComicNumberField(value: 2, onChanged: (_) {}, errorText: error),
    'a time range picker': (error) => ComicTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => ComicDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a text area': (error) =>
        ComicTextArea(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a select': (error) => ComicSelect<String>(
      options: const [
        ComicSelectOption('Lima', 'Lima'),
        ComicSelectOption('Oslo', 'Oslo'),
      ],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a checkbox group': (error) => ComicCheckboxGroup<String>(
      label: const Text('City'),
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a radio group': (error) => ComicRadioGroup<String>(
      labelText: 'City',
      options: const [ComicRadio('Lima', 'Lima'), ComicRadio('Oslo', 'Oslo')],
      onChanged: (_) {},
      errorText: error,
    ),
    'a file upload': (error) =>
        ComicFileUpload(labelText: 'City', errorText: error),
    'a password field': (error) => ComicPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) =>
        ComicInputGroup(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a multi select': (error) => ComicMultiSelect<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => ComicDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      onChanged: (_) {},
      errorText: error,
    ),
    'a one-time code': (error) =>
        ComicInputOtp(labelText: 'City', onChanged: (_) {}, errorText: error),
    'a date picker': (error) =>
        ComicDatePicker(onChanged: (_) {}, errorText: error),
    'a time picker': (error) =>
        ComicTimePicker(onChanged: (_) {}, errorText: error),
    'a date field': (error) => ComicDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => ComicCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
  },
);
