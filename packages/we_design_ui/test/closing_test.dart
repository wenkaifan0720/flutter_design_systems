// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => WeApp(home: home),
  parts: {
    'an action sheet': () => Builder(
      builder: (context) => WeButton(
        onPressed: () => showWeActionSheet(
          context: context,
          actions: [
            WeSheetAction('Pin', onPressed: () {}),
            WeSheetAction('Mute', onPressed: () {}),
          ],
        ),
        child: const Text('More'),
      ),
    ),
    'a command palette': () => Builder(
      builder: (context) => WeButton(
        onPressed: () => showWeCommandPalette(
          context,
          commands: [
            WeCommand(label: 'Rename', onPressed: () {}),
            WeCommand(label: 'Move', onPressed: () {}),
          ],
        ),
        child: const Text('Commands'),
      ),
    ),
  },
);
