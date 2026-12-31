// Right to left the words of a field, its hint and what stands over it have one
// edge, and the caret of an empty field stands beside the hint's first letter.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  const hint = 'اكتب تعليقًا';
  final field = find.byKey(const Key('field'));

  Future<RenderEditable> show(
    WidgetTester tester, {
    TextDirection direction = TextDirection.rtl,
    TextDirection? own,
    int? maxLines = 1,
    double cursorWidth = 2,
    TextAlign align = TextAlign.start,
    String words = '',
  }) async {
    final controller = TextEditingController(text: words);
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (context, _) => Directionality(
          textDirection: direction,
          child: Overlay.wrap(
            child: Center(
              child: SizedBox(
                key: const Key('field'),
                width: 300,
                child: RawTextField(
                  controller: controller,
                  focusNode: focusNode,
                  hintText: hint,
                  textDirection: own,
                  textAlign: align,
                  cursorWidth: cursorWidth,
                  maxLines: maxLines,
                  style: const TextStyle(fontSize: 20),
                  builder: (context, field) =>
                      RawTextFieldHint(field: field, hint: const Text(hint)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    focusNode.requestFocus();
    await tester.pump();
    return tester
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable;
  }

  Rect caretOf(RenderEditable editable, int at) {
    final caret = editable.getLocalRectForCaret(TextPosition(offset: at));
    return caret.shift(editable.localToGlobal(Offset.zero));
  }

  double endOf(RenderEditable editable, int length) => editable
      .localToGlobal(
        Offset(
          editable
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: length),
              )
              .map((box) => box.right)
              .reduce((a, b) => a > b ? a : b),
          0,
        ),
      )
      .dx;

  for (final maxLines in [1, null]) {
    testWidgets('the words begin at the hint\'s edge, lines $maxLines', (
      tester,
    ) async {
      await show(tester, maxLines: maxLines);
      final edge = tester.getRect(field).right;
      expect(tester.getRect(find.text(hint)).right, edge);
      for (final own in [null, TextDirection.rtl]) {
        final editable = await show(
          tester,
          words: 'نعم',
          maxLines: maxLines,
          own: own,
        );
        expect(endOf(editable, 3), moreOrLessEquals(edge, epsilon: .01));
      }
    });
  }

  for (final cursorWidth in [1.0, 1.5, 2.0]) {
    testWidgets('an empty field\'s caret of $cursorWidth stands beside the '
        'hint', (tester) async {
      final editable = await show(tester, cursorWidth: cursorWidth);
      final caret = caretOf(editable, 0);
      final edge = tester.getRect(find.text(hint)).right;
      expect(caret.left, greaterThanOrEqualTo(edge));
      expect(caret.left, lessThan(edge + 1.5));
      expect(caret.width, cursorWidth);
    });
  }

  testWidgets('the field is no wider for it', (tester) async {
    for (final direction in TextDirection.values) {
      await show(tester, direction: direction);
      expect(tester.getSize(find.byType(RawTextField)).width, 300);
    }
  });

  testWidgets('words in the middle stand in the middle', (tester) async {
    final editable = await show(tester, words: 'نعم', align: TextAlign.center);
    final boxes = editable.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 3),
    );
    final middle = (boxes.first.left + boxes.first.right) / 2;
    expect(
      editable.localToGlobal(Offset(middle, 0)).dx,
      moreOrLessEquals(tester.getCenter(field).dx, epsilon: .01),
    );
  });

  testWidgets('left to right nothing moves', (tester) async {
    final editable = await show(
      tester,
      direction: TextDirection.ltr,
      words: 'Yes',
    );
    expect(editable.size.width, 300);
    expect(editable.localToGlobal(Offset.zero).dx, tester.getRect(field).left);
  });

  testWidgets('a field as wide as its words holds them on one line', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'نعم');
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          builder: (context, _) => Directionality(
            textDirection: direction,
            child: Center(
              child: IntrinsicWidth(
                child: RawTextField(
                  controller: controller,
                  focusNode: focusNode,
                  maxLines: null,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(RawTextField)).height, 20);
    }
  });
}
