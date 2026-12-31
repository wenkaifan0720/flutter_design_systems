// Enter in a field that suggests options: the user can type on.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => NothingApp(home: home),
  fields: {
    'a combobox': () => NothingCombobox<String>(
      options: const ['Hall', 'Garden'],
      onSelected: (_) {},
    ),
    'a tag input': () => NothingTagInput<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
