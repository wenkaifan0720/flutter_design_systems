// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => ApplianceApp(home: home),
  fields: {
    'a checkbox group': (error) => ApplianceCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => ApplianceRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      value: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a number field': (error) =>
        ApplianceStepper(value: 2, onChanged: (_) {}, errorText: error),
    'a time range picker': (error) => ApplianceTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => ApplianceDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => ApplianceDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => ApplianceDateField(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => ApplianceDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) => ApplianceTimePicker(
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: (_) {},
      errorText: error,
    ),
    'a password field': (error) => AppliancePasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => ApplianceInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a combobox': (error) => ApplianceCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => ApplianceTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => ApplianceDropZone(
      label: const Text('City'),
      onPressed: () {},
      errorText: error,
    ),
    'a select': (error) => ApplianceSelect<String>(
      items: const [
        ApplianceSelectItem(value: 'Lima', label: Text('Lima')),
        ApplianceSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) => ApplianceTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
  },
  errorWidgets: {
    'a form field': (error) => ApplianceField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a date and time picker': (error) => ApplianceDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date picker': (error) => ApplianceDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date field': (error) => ApplianceDateField(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a date range picker': (error) => ApplianceDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      error: error,
    ),
    'a password field': (error) => AppliancePasswordField(
      labelText: 'City',
      error: error,
      onChanged: (_) {},
    ),
    'an input group': (error) =>
        ApplianceInputGroup(labelText: 'City', error: error, onChanged: (_) {}),
    'a combobox': (error) => ApplianceCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a tag input': (error) => ApplianceTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a select': (error) => ApplianceSelect<String>(
      items: const [
        ApplianceSelectItem(value: 'Lima', label: Text('Lima')),
        ApplianceSelectItem(value: 'Oslo', label: Text('Oslo')),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a text field': (error) =>
        ApplianceTextField(labelText: 'City', error: error, onChanged: (_) {}),
  },
);
