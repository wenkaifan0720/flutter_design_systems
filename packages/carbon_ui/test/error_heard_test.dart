// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => CarbonApp(home: home),
  fields: {
    'a checkbox group': (error) =>
        CarbonCheckboxGroup(errorText: error, children: const []),
    'a checkbox group in a row': (error) => CarbonCheckboxOptions<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a radio group': (error) => CarbonRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a date and time picker': (error) => CarbonDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) => CarbonPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => CarbonInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) =>
        CarbonOtpField(onChanged: (_) {}, errorText: error),
    'a number field': (error) => CarbonNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a phone field': (error) => CarbonPhoneField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a money field': (error) => CarbonMoneyField(
      value: null,
      currencies: const ['EUR', 'USD'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => CarbonSelect<String>(
      items: const [
        CarbonSelectItem(value: 'Lima', label: 'Lima'),
        CarbonSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => CarbonCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => CarbonTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => CarbonFileUpload(
      onPressed: () {},
      buttonLabel: const Text('City'),
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => CarbonDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => CarbonDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => CarbonTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => CarbonTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        CarbonTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
  errorWidgets: {
    'a form field': (error) => CarbonField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a date and time picker': (error) => CarbonDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a password field': (error) =>
        CarbonPasswordField(labelText: 'City', error: error, onChanged: (_) {}),
    'an input group': (error) =>
        CarbonInputGroup(labelText: 'City', error: error, onChanged: (_) {}),
    'a one-time code': (error) =>
        CarbonOtpField(onChanged: (_) {}, error: error),
    'a number field': (error) => CarbonNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a select': (error) => CarbonSelect<String>(
      items: const [
        CarbonSelectItem(value: 'Lima', label: 'Lima'),
        CarbonSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a combobox': (error) => CarbonCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a tag input': (error) => CarbonTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a file upload': (error) => CarbonFileUpload(
      onPressed: () {},
      buttonLabel: const Text('City'),
      labelText: 'City',
      error: error,
    ),
    'a date picker': (error) => CarbonDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => CarbonDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a time field': (error) => CarbonTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a time range picker': (error) => CarbonTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        CarbonTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
