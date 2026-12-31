// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => CivicApp(home: home),
  parts: {
    'a combobox': () => CivicCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => CivicMultiSelect<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
