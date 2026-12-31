// Enter in a field that suggests options: the user can type on.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => PolariscopeApp(home: home),
  fields: {
    'a combobox': () => PolariscopeCombobox<String>(
      options: const ['Hall', 'Garden'],
      displayStringForOption: (option) => option,
      onSelected: (_) {},
    ),
    'a tag input': () => PolariscopeTagInput<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
