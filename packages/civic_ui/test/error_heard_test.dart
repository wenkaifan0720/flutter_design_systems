// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => CivicApp(home: home),
  fields: {
    'a rating': (error) => CivicRating(
      value: 1,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => CivicRadioGroup<String>(
      groupValue: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
      children: const [],
    ),
    'a number field': (error) => CivicNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text area': (error) =>
        CivicTextArea(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a multi select': (error) => CivicMultiSelect<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a checkbox group': (error) => CivicCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a slider': (error) => CivicSlider(
      value: 1,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a range slider': (error) => CivicRangeSlider(
      values: const RawRangeValues(1, 2),
      max: 10,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => CivicCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a toggle group': (error) => CivicToggleGroup<String>(
      segments: const [
        CivicSegment(value: 'Lima', label: 'Lima'),
        CivicSegment(value: 'Oslo', label: 'Oslo'),
      ],
      selected: const {'Lima'},
      onSelectionChanged: null,
      labelText: 'City',
      errorText: error,
    ),
    'a segmented control': (error) => CivicSegmentedControl<String>(
      segments: const [
        CivicSegment(value: 'Lima', label: 'Lima'),
        CivicSegment(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => CivicDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => CivicDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => CivicTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time input': (error) => CivicTimeInput(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => CivicFileUpload(
      chooseLabel: 'City',
      emptyLabel: 'City',
      onChoose: null,
      labelText: 'City',
      errorText: error,
    ),
    'a one-time code': (error) =>
        CivicCodeField(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a fieldset': (error) =>
        CivicFieldset(labelText: 'City', errorText: error, children: const []),
    'a password field': (error) => CivicPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a text field': (error) =>
        CivicTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a select': (error) => CivicSelect<String>(
      value: null,
      onChanged: (_) {},
      items: const [
        CivicSelectItem(value: 'Lima', label: 'Lima'),
        CivicSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => CivicDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a color picker': (error) => CivicColorPicker(
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
  },
  errorWidgets: {
    'a date input': (error) => CivicDateInput(
      labelText: 'City',
      dayLabel: 'Day',
      monthLabel: 'Month',
      yearLabel: 'Year',
      error: error,
    ),
    'a text area': (error) =>
        CivicTextArea(labelText: 'City', error: error, onChanged: (_) {}),
    'a file upload': (error) => CivicFileUpload(
      chooseLabel: 'City',
      emptyLabel: 'City',
      onChoose: null,
      labelText: 'City',
      error: error,
    ),
    'a fieldset': (error) => CivicFieldset(
      labelText: 'City',
      error: error,
      children: const [Text('Lima')],
    ),
    'a text field': (error) =>
        CivicTextField(labelText: 'City', error: error, onChanged: (_) {}),
    'a select': (error) => CivicSelect<String>(
      value: null,
      onChanged: (_) {},
      items: const [
        CivicSelectItem(value: 'Lima', label: 'Lima'),
        CivicSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      labelText: 'City',
      error: error,
    ),
  },
);
