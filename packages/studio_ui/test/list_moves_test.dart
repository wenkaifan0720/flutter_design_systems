// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => StudioApp(home: home),
  parts: {
    'a combobox': () => StudioCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
      labelOf: (o) => o,
    ),
    'a field with tags': () => StudioTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
      labelOf: (o) => o,
    ),
  },
);
