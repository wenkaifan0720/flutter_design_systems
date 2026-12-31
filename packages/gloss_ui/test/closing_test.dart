// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => GlossApp(home: home),
  parts: {
    'a split button': () => GlossSplitButton(
      label: const Text('Save'),
      onPressed: () {},
      actions: [GlossSplitAction(label: 'Save a copy', onPressed: () {})],
    ),
  },
);
