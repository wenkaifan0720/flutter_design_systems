// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => GlossApp(home: home),
  fields: {
    'a checkbox group': (error) => GlossCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => GlossRadioGroup<String>(
      errorText: error,
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
    ),
    'a number field': (error) =>
        GlossStepper(errorText: error, value: 2, onChanged: (_) {}),
    'a text area': (error) =>
        GlossTextArea(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a password field': (error) => GlossPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) =>
        GlossInputGroup(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a combobox': (error) => GlossCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => GlossTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => GlossDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => GlossDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => GlossTimePicker(
      errorText: error,
      value: const GlossTime(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
    'a time range picker': (error) => GlossTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => GlossDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => GlossSelect<String>(
      items: const [
        GlossSelectItem(value: 'Lima', label: Text('Lima')),
        GlossSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) =>
        GlossFileDrop(errorText: error, onChoose: null, labelText: 'City'),
    'a text field': (error) =>
        GlossTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
  errorWidgets: {
    'a form field': (error) => GlossFormField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a text area': (error) =>
        GlossTextArea(labelText: 'City', error: error, onChanged: (_) {}),
    'a password field': (error) =>
        GlossPasswordField(labelText: 'City', error: error, onChanged: (_) {}),
    'an input group': (error) =>
        GlossInputGroup(labelText: 'City', error: error, onChanged: (_) {}),
    'a combobox': (error) => GlossCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a tag input': (error) => GlossTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a date picker': (error) => GlossDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => GlossDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date and time picker': (error) => GlossDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a select': (error) => GlossSelect<String>(
      items: const [
        GlossSelectItem(value: 'Lima', label: Text('Lima')),
        GlossSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        GlossTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
