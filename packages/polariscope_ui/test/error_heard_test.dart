// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => PolariscopeApp(home: home),
  fields: {
    'a date picker': (error) => PolariscopeDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      label: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => PolariscopeDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      label: 'City',
      errorText: error,
    ),
    'a time field': (error) => PolariscopeTimeField(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a date field': (error) => PolariscopeDateField(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => PolariscopeTimeRangePicker(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => PolariscopeDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      label: 'City',
      errorText: error,
    ),
    'a password field': (error) => PolariscopePasswordField(
      label: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a combobox': (error) => PolariscopeCombobox<String>(
      options: const ['Lima', 'Oslo'],
      displayStringForOption: (o) => o,
      onSelected: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a text field': (error) => PolariscopeTextField(
      label: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a select': (error) => PolariscopeSelect<String>(
      items: const [
        PolariscopeSelectItem(value: 'Lima', label: 'Lima'),
        PolariscopeSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a number field': (error) => PolariscopeNumberField(
      value: null,
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a one-time code': (error) =>
        PolariscopeOtpField(onChanged: (_) {}, label: 'City', errorText: error),
    'a tag input': (error) => PolariscopeTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      label: 'City',
      errorText: error,
    ),
    'a file upload': (error) => PolariscopeFileUpload(
      onPressed: () {},
      buttonLabel: 'City',
      label: 'City',
      errorText: error,
    ),
    'a checkbox group': (error) => PolariscopeCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      value: const {'Lima'},
      onChanged: (_) {},
      errorText: error,
    ),
    'a radio group': (error) => PolariscopeRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      groupValue: null,
      onChanged: (_) {},
      errorText: error,
    ),
  },
);
