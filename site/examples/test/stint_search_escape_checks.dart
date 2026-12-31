// Escape closes the search in every edition, on a phone's width too, where it
// may fill the page: a narrow window on a computer looks the same.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  for (final look in looks) {
    for (final width in const [402.0, 1440.0]) {
      testWidgets('$look at ${width.round()}: Escape closes the search', (
        tester,
      ) async {
        tester.view
          ..physicalSize = Size(width, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        // Today has no field of its own.
        final app = await tester.runAsync(
          () => studies.openStudy(look, const StintLaunch()),
        );
        await tester.pumpWidget(app!);
        await _rest(tester);
        final field = find.byType(EditableText);
        final before = field.evaluate().length;
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await _rest(tester);
        expect(field.evaluate().length, greaterThan(before));
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await _rest(tester);
        expect(field.evaluate().length, before);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
