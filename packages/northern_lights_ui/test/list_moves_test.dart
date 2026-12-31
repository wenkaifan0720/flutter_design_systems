// The list of a combobox and of a field with tags opens and closes with a movement, as a select's.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/closing.dart';

// Without its light, which takes a second to draw in each picture.
final AuroraThemeData _theme = AuroraThemeData.light(
  effects: AuroraEffects.plain,
);

void main() => testClosing(
  moves: true,
  app: (home) => AuroraApp(theme: _theme, home: home),
  parts: {
    'a combobox': () => AuroraCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Lisbon', 'Oslo'],
      onSelected: (_) {},
    ),
    'a field with tags': () => AuroraTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home', 'Travel'],
      values: const [],
      onChanged: (_) {},
    ),
  },
);
