// Enter in a field that suggests options: the user can type on.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => CyberdeckApp(home: home),
  fields: {
    'a combobox': () => CyberdeckCombobox<String>(
      options: const ['Hall', 'Garden'],
      onSelected: (_) {},
    ),
    'a tag input': () => CyberdeckTagInput<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
