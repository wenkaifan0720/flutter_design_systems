// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => OneApp(home: home),
  parts: {
    'a combobox': () => OneCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      displayStringForOption: (option) => option,
      onSelected: (_) {},
    ),
    'a field with tags': () => OneTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
