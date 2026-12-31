// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => CarbonApp(home: home),
  parts: {
    'a combobox': () => CarbonCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => CarbonTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
