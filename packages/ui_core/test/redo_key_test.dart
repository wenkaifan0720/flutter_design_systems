// Control Y does in a field again what was undone, on Windows and Linux, as
// their own fields do. Flutter knows only Control Shift Z there. In a browser
// both keys are the browser's.
@TestOn('vm')
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

void main() {
  // What the app hears of the key, above the field.
  Future<(TextEditingController, List<String>)> field(
    WidgetTester tester,
  ) async {
    final words = TextEditingController(text: 'Tea');
    addTearDown(words.dispose);
    final app = <String>[];
    await tester.pumpWidget(
      harness(
        CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyY, control: true): () =>
                app.add('Y'),
          },
          child: RawTextField(
            controller: words,
            autofocus: true,
            builder: (_, field) => field.editableText,
          ),
        ),
      ),
    );
    // The history keeps a text once it has stood for half a second.
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(EditableText), 'Tea and cake');
    await tester.pump(const Duration(seconds: 1));
    return (words, app);
  }

  testWidgets(
    'Control Y takes back an undo',
    (tester) async {
      final (words, app) = await field(tester);
      await _press(tester, LogicalKeyboardKey.keyZ);
      expect(words.text, 'Tea');
      await _press(tester, LogicalKeyboardKey.keyY);
      expect(words.text, 'Tea and cake');
      // Nothing is left to do again.
      await _press(tester, LogicalKeyboardKey.keyY);
      expect(words.text, 'Tea and cake');
      expect(app, isEmpty);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('with Shift or Alt it is another key', (tester) async {
    final (words, _) = await field(tester);
    await _press(tester, LogicalKeyboardKey.keyZ);
    for (final held in [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.altLeft,
    ]) {
      await tester.sendKeyDownEvent(held);
      await _press(tester, LogicalKeyboardKey.keyY);
      await tester.sendKeyUpEvent(held);
      expect(words.text, 'Tea');
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
    'elsewhere the key is the app\'s',
    (tester) async {
      final (words, app) = await field(tester);
      words.text = 'Coffee';
      await _press(tester, LogicalKeyboardKey.keyY);
      expect(words.text, 'Coffee');
      expect(app, ['Y']);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );
}
