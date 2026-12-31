// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => ClayApp(home: home),
  parts: {
    'a split button': () => ClaySplitButton(
      label: const Text('Save'),
      onPressed: () {},
      actions: [ClaySplitAction(label: 'Save a copy', onPressed: () {})],
    ),
  },
);
