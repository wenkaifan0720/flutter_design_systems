// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:ui_core/ui_core.dart' show RawButton;
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => FrostedApp(home: home),
  fields: {
    'a date range picker': (error) => FrostedDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      onChanged: (_) {},
      errorText: error,
    ),
    'a text field': (error) => FrostedTextField(
      labelText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'a text area': (error) =>
        FrostedTextArea(labelText: 'City', onChanged: (_) {}, errorText: error),
    'a number field': (error) => FrostedNumberField(
      value: 2,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => FrostedSelect<String>(
      options: const [
        FrostedSelectOption('Lima', Text('Lima')),
        FrostedSelectOption('Oslo', Text('Oslo')),
      ],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => FrostedDateField(
      labelText: 'City',
      value: null,
      onChanged: (_) {},
      errorText: error,
    ),
    'a date range field': (error) => FrostedDateRangeField(
      labelText: 'City',
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      errorText: error,
    ),
    'a password field': (error) => FrostedPasswordField(
      labelText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'an input group': (error) => FrostedInputGroup(
      labelText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'a one-time code': (error) =>
        FrostedInputOtp(labelText: 'City', onChanged: (_) {}, errorText: error),
    'a radio group': (error) => FrostedRadioGroup<String>(
      options: const [
        FrostedRadio('Lima', Text('Lima')),
        FrostedRadio('Oslo', Text('Oslo')),
      ],
      labelText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'a file upload': (error) =>
        FrostedFileUpload(labelText: 'City', errorText: error),
    'a checkbox group': (error) => FrostedCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => FrostedCombobox<String>(
      labelText: 'City',
      onSelected: (_) {},
      errorText: error,
    ),
    'a multi select': (error) => FrostedMultiSelect<String>(
      labelText: 'City',
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      errorText: error,
    ),
    'a time picker': (error) =>
        FrostedTimePicker(onChanged: (_) {}, errorText: error),
    'a date picker': (error) =>
        FrostedDatePicker(onChanged: (_) {}, errorText: error),
    'a time range picker': (error) => FrostedTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => FrostedDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
  },
  errorWidgets: {
    'a form field': (error) => FrostedFormField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a text field': (error) =>
        FrostedTextField(labelText: 'City', onChanged: (_) {}, error: error),
    'a text area': (error) =>
        FrostedTextArea(labelText: 'City', onChanged: (_) {}, error: error),
    'a select': (error) => FrostedSelect<String>(
      options: const [
        FrostedSelectOption('Lima', Text('Lima')),
        FrostedSelectOption('Oslo', Text('Oslo')),
      ],
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a date field': (error) => FrostedDateField(
      labelText: 'City',
      value: null,
      onChanged: (_) {},
      error: error,
    ),
    'a date range field': (error) => FrostedDateRangeField(
      labelText: 'City',
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      error: error,
    ),
    'a password field': (error) => FrostedPasswordField(
      labelText: 'City',
      onChanged: (_) {},
      error: error,
    ),
    'an input group': (error) =>
        FrostedInputGroup(labelText: 'City', onChanged: (_) {}, error: error),
    'a one-time code': (error) =>
        FrostedInputOtp(labelText: 'City', onChanged: (_) {}, error: error),
    'a radio group': (error) => FrostedRadioGroup<String>(
      options: const [
        FrostedRadio('Lima', Text('Lima')),
        FrostedRadio('Oslo', Text('Oslo')),
      ],
      labelText: 'City',
      onChanged: (_) {},
      error: error,
    ),
    'a file upload': (error) =>
        FrostedFileUpload(labelText: 'City', error: error),
    'a combobox': (error) => FrostedCombobox<String>(
      labelText: 'City',
      onSelected: (_) {},
      error: error,
    ),
    'a multi select': (error) => FrostedMultiSelect<String>(
      labelText: 'City',
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      error: error,
    ),
    'a date and time picker': (error) => FrostedDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
  },
);
