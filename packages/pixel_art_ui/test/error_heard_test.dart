// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => PixelApp(home: home),
  fields: {
    'a checkbox group': (error) =>
        PixelCheckboxGroup(errorText: error, children: const []),
    'a radio group': (error) => PixelRadioGroup<String>(
      options: const ['Lima', 'Oslo'],
      groupValue: null,
      labelOf: (o) => o,
      onChanged: (_) {},
      errorText: error,
    ),
    'a date picker': (error) => PixelDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date range picker': (error) => PixelDateRangePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a time field': (error) => PixelTimeField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => PixelTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => PixelDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) => PixelPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a one-time code': (error) =>
        PixelOtpField(onChanged: (_) {}, labelText: 'City', errorText: error),
    'a number field': (error) => PixelNumberField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => PixelCombobox<String>(
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) => PixelFileUpload(
      onPressed: () {},
      buttonLabel: const Text('City'),
      labelText: 'City',
      errorText: error,
    ),
    'a select': (error) => PixelSelect<String>(
      items: const [
        PixelSelectItem(value: 'Lima', label: 'Lima'),
        PixelSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a tag input': (error) => PixelTagInput<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a text field': (error) =>
        PixelTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
  },
);
