import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'support/stint.dart';

/// Search opens by the platform's own key: on a Mac Control-K is the text field's, where it deletes to the end of the line.
void main() {
  setUpAll(loadFaces);

  testWidgets(
    "Search opens by the platform's key alone",
    (tester) async {
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=tasks&layout=list'));
      await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
      Future<void> wait() async {
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await wait();
      final field = find.byWidgetPredicate((w) => w is EditableText);
      final before = field.evaluate().length;
      Future<void> press(LogicalKeyboardKey held) async {
        await tester.sendKeyDownEvent(held);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(held);
        await wait();
      }

      final (own, other) = stintCommandKey
          ? (LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.controlLeft)
          : (LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.metaLeft);
      await press(other);
      expect(field, findsNWidgets(before));
      await press(own);
      expect(field, findsNWidgets(before + 1));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.windows}),
  );
}
