// Carbon's character counter (`.cds--text-area__label-counter`): a field
// with maxLength shows "n/max" at the end of its label row, in the label's
// type, takes no more characters, and tells a screen reader the most it
// takes; a field without maxLength shows no counter.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

void main() {
  for (final rtl in [false, true]) {
    testWidgets('counter at the label row end${rtl ? ' (RTL)' : ''}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpCarbon(
        tester,
        const CarbonTextField(labelText: 'Note', maxLength: 5),
        direction: rtl ? TextDirection.rtl : TextDirection.ltr,
      );
      final field = tester.getRect(find.byType(CarbonTextField));
      final count = tester.getRect(find.text('0/5'));
      final name = tester.getRect(find.text('Note'));
      expect(count.center.dy, moreOrLessEquals(name.center.dy, epsilon: 0.5));
      if (rtl) {
        expect(count.left, moreOrLessEquals(field.left, epsilon: 0.5));
      } else {
        expect(count.right, moreOrLessEquals(field.right, epsilon: 0.5));
      }
      final words = tester.renderObject<RenderParagraph>(find.text('0/5'));
      final named = tester.renderObject<RenderParagraph>(find.text('Note'));
      expect(words.text.style?.fontSize, named.text.style?.fontSize);
      expect(words.text.style?.color, named.text.style?.color);
      expect(
        tester
            .getSemantics(find.byType(EditableText))
            .getSemanticsData()
            .maxValueLength,
        5,
      );

      await tester.enterText(find.byType(EditableText), 'abcdefg');
      await tester.pump();
      expect(find.text('5/5'), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'abcde',
      );
      semantics.dispose();
    });
  }

  testWidgets('no counter without maxLength', (tester) async {
    await pumpCarbon(tester, const CarbonTextField(labelText: 'Note'));
    expect(find.textContaining('/'), findsNothing);
  });
}
