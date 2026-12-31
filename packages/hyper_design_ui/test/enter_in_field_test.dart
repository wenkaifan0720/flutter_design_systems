// Enter in a field that suggests options: the user can type on.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => HyperApp(home: home),
  fields: {
    'a combobox': () => HyperCombobox<String>(
      options: const ['Hall', 'Garden'],
      displayStringForOption: (option) => option,
      onSelected: (_) {},
    ),
    'a tag input': () => HyperTagInput<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
