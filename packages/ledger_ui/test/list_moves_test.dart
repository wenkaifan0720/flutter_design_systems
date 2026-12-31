// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => LedgerApp(currency: 'USD', home: home),
  parts: {
    'a combobox': () => LedgerCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => LedgerMultiSelect<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
