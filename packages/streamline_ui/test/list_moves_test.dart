// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => StreamlineApp(home: home),
  parts: {
    'a combobox': () => StreamlineCombobox<String>(
      label: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
      displayStringForOption: (o) => o,
    ),
    'a field with tags': () => StreamlineTagInput<String>(
      label: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
