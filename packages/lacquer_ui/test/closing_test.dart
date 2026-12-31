// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => LacquerApp(home: home),
  parts: {
    'a split button': () => LacquerSplitButton(
      label: const Text('Save'),
      onPressed: () {},
      actions: [RawSplitAction(label: 'Save a copy', onPressed: () {})],
    ),
  },
);
