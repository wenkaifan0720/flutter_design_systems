// Enter in a field that suggests options: the user can type on.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => OneApp(home: home),
  fields: {
    'a combobox': () => OneCombobox<String>(
      options: const ['Hall', 'Garden'],
      displayStringForOption: (option) => option,
      onSelected: (_) {},
    ),
    'a tag input': () => OneTagInput<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
