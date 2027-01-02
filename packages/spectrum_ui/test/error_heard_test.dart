// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => SpectrumApp(home: home),
  fields: {
    'a checkbox group': (error) => SpectrumCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      value: const {'Lima'},
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a radio group': (error) => SpectrumRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => SpectrumComboBox<String>(
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => SpectrumDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => SpectrumTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => SpectrumTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date picker': (error) => SpectrumDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => SpectrumDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a phone field': (error) => SpectrumPhoneField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a money field': (error) => SpectrumMoneyField(
      value: null,
      currencies: const ['EUR', 'USD'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a number field': (error) => SpectrumNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a one-time code': (error) => SpectrumOtpField(
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) => SpectrumPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a select': (error) => SpectrumPicker<String>(
      items: const [
        SpectrumPickerItem(value: 'Lima', label: 'Lima'),
        SpectrumPickerItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a search field': (error) => SpectrumSearchField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a tag group': (error) => SpectrumTagGroup(
      labelText: 'City',
      errorText: error,
      children: const [],
    ),
    'a tag input': (error) => SpectrumTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) => SpectrumTextField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
  },
);
