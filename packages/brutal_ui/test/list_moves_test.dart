// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => BrutalApp(home: home),
  parts: {
    'a combobox': () => BrutalCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
      displayStringForOption: (o) => o,
    ),
    'a field with tags': () => BrutalTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
      displayStringForOption: (o) => o,
    ),
  },
);
