// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  moves: true,
  app: (home) => PolariscopeApp(home: home),
  parts: {
    'a combobox': () => PolariscopeCombobox<String>(
      label: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
      displayStringForOption: (o) => o,
    ),
    'a field with tags': () => PolariscopeTagInput<String>(
      label: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
