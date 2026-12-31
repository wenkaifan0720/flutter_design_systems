// Enter in a field that suggests options: the user can type on.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => WeApp(home: home),
  fields: {
    'a combobox': () => WeCombobox<String>(
      options: const ['Hall', 'Garden'],
      onSelected: (_) {},
    ),
    'a tag input': () => WeTagInput<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
