// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => LacquerApp(home: home),
  fields: {
    'a radio group': (error) => LacquerRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a text area': (error) =>
        LacquerTextArea(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a password field': (error) => LacquerPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => LacquerInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a number field': (error) =>
        LacquerNumberField(value: null, onChanged: (_) {}, errorText: error),
    'a combobox': (error) => LacquerCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => LacquerTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => LacquerFileDrop(
      onChoose: null,
      chooseLabel: const Text('City'),
      labelText: 'City',
      errorText: error,
    ),
    'a fieldset': (error) => LacquerFieldset(
      labelText: 'City',
      errorText: error,
      children: const [],
    ),
    'a checkbox group': (error) => LacquerCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => LacquerDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => LacquerDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => LacquerTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => LacquerTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => LacquerDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => LacquerTimePicker(
      value: const LacquerTime(hour: 9, minute: 30),
      onChanged: (_) {},
      errorText: error,
    ),
    'a text field': (error) => LacquerTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a select': (error) => LacquerSelect<String>(
      items: const [
        LacquerSelectItem(value: 'Lima', label: Text('Lima')),
        LacquerSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
  },
  errorWidgets: {
    'a form field': (error) => LacquerField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a text field': (error) =>
        LacquerTextField(labelText: 'City', error: error, onChanged: (_) {}),
    'a select': (error) => LacquerSelect<String>(
      items: const [
        LacquerSelectItem(value: 'Lima', label: Text('Lima')),
        LacquerSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
  },
);
