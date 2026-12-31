// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => CivicApp(home: home),
  parts: {
    'a dialog': () => Builder(
      builder: (context) => CivicButton(
        onPressed: () => showCivicDialog<void>(
          context: context,
          builder: (context) => CivicDialog(title: const Text('Draft details')),
        ),
        child: const Text('Details'),
      ),
    ),
  },
);
