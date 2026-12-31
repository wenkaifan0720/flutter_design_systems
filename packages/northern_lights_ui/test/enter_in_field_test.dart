// Enter in a field that suggests options: the user can type on.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => AuroraApp(home: home),
  fields: {
    'a combobox': () => AuroraCombobox<String>(
      options: const ['Hall', 'Garden'],
      onSelected: (_) {},
    ),
    'a tag input': () => AuroraTagInput<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
