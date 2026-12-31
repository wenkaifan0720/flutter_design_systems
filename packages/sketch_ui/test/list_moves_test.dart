// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => SketchApp(home: home),
  parts: {
    'a combobox': () => SketchCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => SketchTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
