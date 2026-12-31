// Enter in a field that suggests options: the user can type on.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => AntApp(home: home),
  fields: {
    'a combobox': () => AntAutoComplete<String>(
      options: const ['Hall', 'Garden'],
      onSelected: (_) {},
    ),
    'a tag input': () => AntMultiSelect<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
