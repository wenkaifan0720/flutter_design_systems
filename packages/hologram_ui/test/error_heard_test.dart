// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => HologramApp(home: home),
  fields: {
    'a date picker': (error) => HologramDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => HologramDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => HologramTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => HologramTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => HologramDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a checkbox group': (error) =>
        HologramCheckboxGroup(errorText: error, children: const []),
    'a tag input': (error) => HologramTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'an input group': (error) => HologramInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a multi select': (error) => HologramMultiSelect<String>(
      options: const ['Lima', 'Oslo'],
      values: const {'Lima'},
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) => HologramPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) => HologramOtpField(
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a number field': (error) => HologramNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => HologramCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => HologramFileUpload(
      onPressed: () {},
      buttonLabel: const Text('City'),
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => HologramSelect<String>(
      items: const [
        HologramSelectItem(value: 'Lima', label: 'Lima'),
        HologramSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) => HologramTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
  },
);
