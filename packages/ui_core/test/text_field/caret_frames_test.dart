// A text field that has the focus and rests asks for a frame when its caret
// comes or goes, not all the time: in a browser each frame draws the whole
// page again, on an iPhone with every pane of glass on it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/caret_fade.dart';
import 'package:ui_core/ui_core.dart';

import '../behaviour_harness.dart';

const _frame = Duration(microseconds: 16667);

// The frames asked for in two seconds, and how often the caret came or went.
Future<(int frames, int blinks)> _rest(WidgetTester tester) async {
  await tester.pumpWidget(
    harness(
      const Center(
        child: SizedBox(width: 200, child: RawTextField(autofocus: true)),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  final field = tester.state<EditableTextState>(find.byType(EditableText));
  expect(field.widget.focusNode.hasFocus, isTrue);
  var frames = 0, blinks = 0, shown = field.cursorCurrentlyVisible;
  for (var i = 0; i < 120; i++) {
    await tester.binding.delayed(_frame);
    if (!tester.binding.hasScheduledFrame) continue;
    frames++;
    await tester.pump();
    if (field.cursorCurrentlyVisible != shown) {
      shown = !shown;
      blinks++;
    }
  }
  return (frames, blinks);
}

void main() {
  testWidgets('in a browser a field at rest asks for a frame only as its caret '
      'comes or goes', (tester) async {
    RawCaretFade.onWeb = true;
    addTearDown(() => RawCaretFade.onWeb = kIsWeb);
    final (frames, blinks) = await _rest(tester);
    expect(blinks, inInclusiveRange(3, 5), reason: 'the caret blinks');
    expect(frames, lessThanOrEqualTo(blinks + 1));
  }, variant: TargetPlatformVariant.all());

  testWidgets('in an app on an iPhone the caret fades', (tester) async {
    await _rest(tester);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText))
          .cursorOpacityAnimates,
      isTrue,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a field that says that its caret fades keeps the fade in a '
      'browser', (tester) async {
    RawCaretFade.onWeb = true;
    addTearDown(() => RawCaretFade.onWeb = kIsWeb);
    await tester.pumpWidget(
      harness(const RawTextField(cursorOpacityAnimates: true)),
    );
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText))
          .cursorOpacityAnimates,
      isTrue,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
