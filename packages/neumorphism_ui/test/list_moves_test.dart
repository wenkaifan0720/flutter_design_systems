// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => NeumorphicApp(home: home),
  parts: {
    'a combobox': () => NeumorphicCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => NeumorphicMultiSelect<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
