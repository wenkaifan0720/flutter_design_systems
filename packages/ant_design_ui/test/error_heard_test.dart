// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => AntApp(home: home),
  fields: {
    'a combobox': (error) => AntAutoComplete<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a checkbox group': (error) => AntCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      value: const {'Lima'},
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => AntRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => AntDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => AntDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => AntTimePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => AntTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        AntInput(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a number field': (error) => AntInputNumber(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a phone field': (error) => AntPhoneField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a money field': (error) => AntMoneyField(
      value: null,
      currencies: const ['EUR', 'USD'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a multi select': (error) => AntMultiSelect<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a one-time code': (error) =>
        AntOtp(onChanged: (_) {}, labelText: 'City', errorText: error),
    'a password field': (error) =>
        AntPassword(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a select': (error) => AntSelect<String>(
      options: const [
        AntSelectOption(value: 'Lima', label: 'Lima'),
        AntSelectOption(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
  },
);
