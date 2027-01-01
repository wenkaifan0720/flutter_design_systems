// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => AuroraApp(home: home),
  fields: {
    'a checkbox group': (error) => AuroraCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      value: const {'Lima'},
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => AuroraRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => AuroraCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => AuroraDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => AuroraTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => AuroraTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => AuroraDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => AuroraDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => AuroraDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => AuroraFileUpload(
      onPressed: () {},
      buttonLabel: 'City',
      labelText: 'City',
      errorText: error,
    ),
    'a number field': (error) => AuroraNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a one-time code': (error) =>
        AuroraOtpField(onChanged: (_) {}, labelText: 'City', errorText: error),
    'a password field': (error) => AuroraPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a select': (error) => AuroraSelect<String>(
      items: const [
        AuroraSelectItem(value: 'Lima', label: 'Lima'),
        AuroraSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => AuroraTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        AuroraTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
);
