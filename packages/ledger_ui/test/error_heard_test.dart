// A screen reader hears the error of a field as it comes, and the field stays where the reader is.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/error_heard.dart';

void main() => testErrorHeard(
  app: (home) => LedgerApp(currency: 'EUR', home: home),
  fields: {
    'a date range picker': (error) => LedgerDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      onChanged: (_) {},
      errorText: error,
    ),
    'a text area': (error) =>
        LedgerTextArea(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a multi select': (error) => LedgerMultiSelect<String>(
      values: const ['Lima', 'Oslo'],
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a combobox': (error) => LedgerCombobox<String>(
      labelText: 'City',
      errorText: error,
      onSelected: (_) {},
    ),
    'an input group': (error) => LedgerInputGroup(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a date picker': (error) => LedgerDatePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a time range picker': (error) => LedgerTimeRangePicker(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date and time picker': (error) => LedgerDateTimePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a date field': (error) => LedgerDateField(
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a date range field': (error) => LedgerDateRangeField(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
      labelText: 'City',
      errorText: error,
    ),
    'a file upload': (error) =>
        LedgerFileUpload(onPick: () {}, labelText: 'City', errorText: error),
    'a one-time code': (error) =>
        LedgerCodeField(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a fieldset': (error) =>
        LedgerFieldset(labelText: 'City', errorText: error, children: const []),
    'a checkbox group': (error) => LedgerCheckboxGroup<String>(
      options: const ['Lima', 'Oslo'],
      labelOf: (o) => o,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a password field': (error) => LedgerPasswordField(
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
    'a text field': (error) =>
        LedgerTextField(labelText: 'City', errorText: error, onChanged: (_) {}),
    'a select': (error) => LedgerSelect<String>(
      items: const [
        LedgerSelectItem(value: 'Lima', label: 'Lima'),
        LedgerSelectItem(value: 'Oslo', label: 'Oslo'),
      ],
      value: null,
      onChanged: (_) {},
      labelText: 'City',
      errorText: error,
    ),
    'a number field': (error) => LedgerStepper(
      value: 1,
      labelText: 'City',
      errorText: error,
      onChanged: (_) {},
    ),
  },
);
