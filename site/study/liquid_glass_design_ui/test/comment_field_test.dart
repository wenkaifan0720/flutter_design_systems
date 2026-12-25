import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// The field for a comment and the key that sends it: the key's middle stands on the field's last line, with one line and with three.
void main() {
  for (final (width, scale) in const [(402.0, 1.0), (402.0, 2.0), (1440.0, 1.0)]) {
    testWidgets('the send key stands on the last line, ${width.round()} wide, text ${scale.round()}00 %', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=en&page=comments&scale=$scale'));
      final settings = StintSettings(launch);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        StintLiquidGlassDesign(
          launch: launch.sharing(settings),
          repository: StintRepository(clock: () => studyMorning),
        ),
      );
      await tester.pumpAndSettle();
      final w = StintWords(StintLanguage.en);
      final field = find.byWidgetPredicate((e) => e is GlassTextField && e.semanticLabel == w.writeComment);
      final key = find.byWidgetPredicate((e) => e is GlassButton && e.semanticLabel == w.send);
      for (final words in const ['Done', 'One\ntwo\nthree']) {
        await tester.enterText(field, words);
        await tester.pumpAndSettle();
        final text = tester.state<EditableTextState>(find.descendant(of: field, matching: find.byType(EditableText))).renderEditable;
        final caret = text.getLocalRectForCaret(TextPosition(offset: words.length));
        final line = text.localToGlobal(caret.center).dy, box = tester.getRect(field);
        // A hint of several lines keeps the field that high under one line of words.
        if (box.bottom - line < box.height / 2 + 1) expect(tester.getCenter(key).dy, closeTo(line, 1.5), reason: words);
        expect(tester.getRect(key).bottom, lessThanOrEqualTo(box.bottom), reason: words);
      }
    });
  }

  testWidgets('Enter sends a comment and Shift+Enter begins a line; one not sent yet waits on its own task', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=en&page=comments')), settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
    final w = StintWords(StintLanguage.en);
    final field = find.byWidgetPredicate((e) => e is GlassTextField && e.semanticLabel == w.writeComment);
    EditableText words() => tester.widget(find.descendant(of: field, matching: find.byType(EditableText)));

    await tester.enterText(field, 'Pinned the north edge');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(words().controller.text, 'Pinned the north edge');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(words().controller.text, isEmpty);
    expect(words().focusNode.hasFocus, isTrue);
    expect(find.text('Pinned the north edge'), findsOneWidget);

    // On the task's other view and back it is still there; on another task it isn't.
    await tester.enterText(field, 'Half a thought');
    await tester.pumpAndSettle();
    Future<void> show(String view) async {
      await tester.tap(find.descendant(of: find.byType(GlassSegmentedControl<TaskView>), matching: find.text(view)).last, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(field, view == w.comments ? findsOneWidget : findsNothing, reason: view);
    }

    await show(w.details);
    await show(w.comments);
    expect(words().controller.text, 'Half a thought');
    await tester.tap(find.bySemanticsLabel(w.back).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit the walking route').first);
    await tester.pumpAndSettle();
    await show(w.comments);
    expect(words().controller.text, isEmpty);
  });
}
