// Enter in a field that suggests options: the user can type on.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/enter_in_field.dart';

void main() => testEnterKeepsField(
  app: (home) => SpectrumApp(home: home),
  fields: {
    'a combobox': () => SpectrumComboBox<String>(
      options: const ['Hall', 'Garden'],
      onSelected: (_) {},
    ),
    'a tag input': () => SpectrumTagInput<String>(
      options: const ['Hall', 'Garden'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
