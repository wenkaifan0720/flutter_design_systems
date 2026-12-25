// The comment field's keys are the same in every look: Enter sends what was
// written and the field keeps the focus, Shift+Enter starts a line and
// sends nothing, and Enter on a word still being composed (as Chinese is
// typed) leaves it with the input method.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

const _written = 'Pinned the north edge';

/// The entry a comment is written in: the one whose node names or hints
/// "Write a comment".
Finder _commentEntry(WidgetTester tester) {
  for (final entry in find.byType(EditableText).evaluate()) {
    var node = tester.getSemantics(find.byWidget(entry.widget));
    while (node.isMergedIntoParent) {
      node = node.parent!;
    }
    final data = node.getSemanticsData();
    if ('${data.label} ${data.hint}'.contains('Write a comment')) {
      return find.byWidget(entry.widget);
    }
  }
  return find.byKey(const ValueKey('no comment entry'));
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Whether a text or a node on the page says [_written], in any case: a
/// look may letter its bubbles in capitals.
bool _shown() {
  final said = RegExp(RegExp.escape(_written), caseSensitive: false);
  return find
          .byWidgetPredicate(
            (w) => w is RichText && said.hasMatch(w.text.toPlainText()),
            skipOffstage: false,
          )
          .evaluate()
          .isNotEmpty ||
      find.bySemanticsLabel(said, skipOffstage: false).evaluate().isNotEmpty;
}

void main() {
  for (final look in looks) {
    testWidgets('$look: Enter sends, Shift+Enter does not', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(
          look,
          StintLaunch(
            place: Place.tasks,
            detail: true,
            taskView: TaskView.comments,
          ),
        ),
      );
      await tester.pumpWidget(app!);
      await _settle(tester);
      final entry = _commentEntry(tester);
      expect(entry, findsOneWidget, reason: 'the comment entry');
      final state = tester.state<EditableTextState>(_commentEntry(tester));
      // The entry by its state: its widget is built anew as it changes.
      final field = find.byElementPredicate(
        (e) => e is StatefulElement && e.state == state,
      );

      // A word being composed: Enter is the input method's.
      await tester.showKeyboard(field);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'ni hao',
          selection: TextSelection.collapsed(offset: 6),
          composing: TextRange(start: 0, end: 6),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);
      expect(state.textEditingValue.text, 'ni hao', reason: 'composing');

      await tester.enterText(field, _written);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await _settle(tester);
      expect(
        state.textEditingValue.text,
        contains(_written),
        reason: 'Shift+Enter sent',
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);
      expect(
        state.textEditingValue.text.trim(),
        isEmpty,
        reason: 'Enter did not send',
      );
      expect(_shown(), isTrue, reason: 'the comment sent shows');
      expect(state.widget.focusNode.hasFocus, isTrue, reason: 'focus kept');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      semantics.dispose();
    });
  }
}
