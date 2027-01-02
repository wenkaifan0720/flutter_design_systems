// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:ui_core/ui_core.dart' show RawButton;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => RetroDesktopApp(home: home),
  fields: {
    'a text field': (error) => RetroDesktopTextField(
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a checkbox': (error) => RetroDesktopCheckRow(
      label: const Text('City'),
      value: false,
      onChanged: (_) {},
      errorText: error,
    ),
    'a number field': (error) => RetroDesktopNumberField(
      value: 2,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => RetroDesktopDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date range field': (error) => RetroDesktopDateRangeField(
      value: null,
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => RetroDesktopTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a search field': (error) => RetroDesktopSearchField(
      hintText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'a one-time code': (error) => RetroDesktopInputOtp(
      labelText: 'City',
      onChanged: (_) {},
      errorText: error,
    ),
    'a select': (error) => RetroDesktopSelect<String>(
      options: const [
        RetroDesktopOption('Lima', 'Lima'),
        RetroDesktopOption('Oslo', 'Oslo'),
      ],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => RetroDesktopRadioGroup<String>(
      labelText: 'City',
      options: const [
        RetroDesktopRadio('Lima', 'Lima'),
        RetroDesktopRadio('Oslo', 'Oslo'),
      ],
      onChanged: (_) {},
      errorText: error,
    ),
    'a text area': (error) => RetroDesktopTextArea(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a password field': (error) => RetroDesktopPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => RetroDesktopInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a combobox': (error) => RetroDesktopCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a fieldset': (error) => RetroDesktopFieldset(
      labelText: 'City',
      errorText: error,
      children: const [],
    ),
    'a checkbox group': (error) => RetroDesktopCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) =>
        RetroDesktopDatePicker(onChanged: (_) {}, errorText: error),
    'a time range picker': (error) => RetroDesktopTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => RetroDesktopDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time picker': (error) =>
        RetroDesktopTimePicker(onChanged: (_) {}, errorText: error),
    'a date range picker': (error) => RetroDesktopDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) =>
        RetroDesktopFileUpload(semanticLabel: 'City', errorText: error),
  },
  errorWidgets: {
    'a form field': (error) => RetroDesktopFormField(
      labelText: 'City',
      error: error,
      child: RawButton(
        onPressed: () {},
        builder: (context, states, child) => const Text('Lima'),
      ),
    ),
    'a text field': (error) => RetroDesktopTextField(
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a date field': (error) => RetroDesktopDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a date range field': (error) => RetroDesktopDateRangeField(
      value: null,
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a time field': (error) => RetroDesktopTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a search field': (error) => RetroDesktopSearchField(
      hintText: 'City',
      onChanged: (_) {},
      error: error,
    ),
    'a one-time code': (error) => RetroDesktopInputOtp(
      labelText: 'City',
      onChanged: (_) {},
      error: error,
    ),
    'a select': (error) => RetroDesktopSelect<String>(
      options: const [
        RetroDesktopOption('Lima', 'Lima'),
        RetroDesktopOption('Oslo', 'Oslo'),
      ],
      onChanged: (_) {},
      labelText: 'City',
      error: error,
    ),
    'a radio group': (error) => RetroDesktopRadioGroup<String>(
      labelText: 'City',
      options: const [
        RetroDesktopRadio('Lima', 'Lima'),
        RetroDesktopRadio('Oslo', 'Oslo'),
      ],
      onChanged: (_) {},
      error: error,
    ),
    'a text area': (error) => RetroDesktopTextArea(
      labelText: 'City',
      error: error,
      onChanged: (_) {},
    ),
    'a password field': (error) => RetroDesktopPasswordField(
      labelText: 'City',
      error: error,
      onChanged: (_) {},
    ),
    'an input group': (error) => RetroDesktopInputGroup(
      labelText: 'City',
      error: error,
      onChanged: (_) {},
    ),
    'a combobox': (error) => RetroDesktopCombobox<String>(
      onSelected: (_) {},
      labelText: 'City',
      error: error,
    ),
  },
);
