// A read-only field that reports its taps (a select's value, a date's)
// takes a screen reader's tap on its own node, as a tap on it.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

SemanticsData _field(WidgetTester tester) =>
    tester.getSemantics(find.byType(EditableText)).getSemanticsData();

void main() {
  testWidgets('a read-only field with onTap takes a screen reader\'s tap: it '
      'takes the focus and reports the tap', (tester) async {
    final semantics = tester.ensureSemantics();
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var taps = 0;
    await tester.pumpWidget(
      harness(
        Center(
          child: SizedBox(
            width: 200,
            child: RawTextField(
              readOnly: true,
              focusNode: focus,
              hintText: 'Size',
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );
    expect(_field(tester).hasAction(SemanticsAction.tap), isTrue);
    semanticsOwner().performAction(
      tester.getSemantics(find.byType(EditableText)).id,
      SemanticsAction.tap,
    );
    await tester.pump();
    expect(taps, 1);
    expect(focus.hasFocus, isTrue);
    semantics.dispose();
  });

  testWidgets('a read-only field with no onTap, or a disabled one, takes no '
      'tap', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final field in [
      const RawTextField(readOnly: true, hintText: 'Size'),
      RawTextField(readOnly: true, enabled: false, onTap: () {}),
    ]) {
      await tester.pumpWidget(
        harness(Center(child: SizedBox(width: 200, child: field))),
      );
      expect(_field(tester).hasAction(SemanticsAction.tap), isFalse);
    }
    semantics.dispose();
  });
}
