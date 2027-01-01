import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

const _button = ValueKey('button');

/// A field with [above] and [under] round its lines, each [line] high, and a button
/// [high] beside it. The field is laid out at its size and [shown] at a part of it.
Widget _row({
  required String words,
  double line = 20,
  double above = 0,
  double under = 0,
  double high = 40,
  double spacing = 8,
  double grain = 0,
  double shown = 1,
  TextDirection direction = TextDirection.ltr,
}) => MediaQuery(
  data: const MediaQueryData(),
  child: Directionality(
    textDirection: direction,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 300,
        child: FieldAndButton(
          spacing: spacing,
          grain: grain,
          field: FittedBox(
            child: SizedBox(
              width: (300 - 40 - spacing) / shown,
              child: Padding(
                padding: EdgeInsets.only(top: above, bottom: under),
                child: EditableText(
                  controller: TextEditingController(text: words),
                  focusNode: FocusNode(),
                  style: TextStyle(fontSize: 10, height: line / 10),
                  cursorColor: const Color(0xFF000000),
                  backgroundCursorColor: const Color(0xFF000000),
                  minLines: 1,
                  maxLines: 6,
                ),
              ),
            ),
          ),
          button: SizedBox(key: _button, width: 40, height: high),
        ),
      ),
    ),
  ),
);

/// The middle of the last line [words] end on.
double _lastLine(WidgetTester tester, String words) {
  final field = tester
      .state<EditableTextState>(find.byType(EditableText))
      .renderEditable;
  return field
      .localToGlobal(
        field.getLocalRectForCaret(TextPosition(offset: words.length)).center,
      )
      .dy;
}

void main() {
  for (final direction in TextDirection.values) {
    for (final words in const ['', 'One', 'One\nTwo\nThree']) {
      for (final (line, high) in const [
        (20.0, 40.0),
        (60.0, 40.0),
        (20.0, 20.0),
      ]) {
        testWidgets(
          'the button stands on the last of ${words.split('\n').length} lines '
          '$line high, $high high itself, ${words.isEmpty ? 'empty, ' : ''}'
          '${direction.name}',
          (tester) async {
            await tester.pumpWidget(
              _row(words: words, line: line, high: high, direction: direction),
            );
            final button = tester.getRect(find.byKey(_button));
            final field = tester.getRect(find.byType(EditableText));
            expect(
              button.center.dy,
              moreOrLessEquals(_lastLine(tester, words), epsilon: .01),
            );
            // Neither is cut, and each keeps its end of the row.
            final row = tester.getRect(find.byType(FieldAndButton));
            expect(row.top, 0);
            expect(
              row.height,
              moreOrLessEquals(
                button.expandToInclude(field).height,
                epsilon: .01,
              ),
            );
            expect(field.width, 300 - 40 - 8);
            expect(
              direction == TextDirection.ltr ? button.right : button.left,
              direction == TextDirection.ltr ? 300 : 0,
            );
          },
        );
      }
    }
  }

  testWidgets('a field with more room over its lines than under them', (
    tester,
  ) async {
    await tester.pumpWidget(_row(words: 'One\nTwo', above: 22, under: 6));
    expect(
      tester.getCenter(find.byKey(_button)).dy,
      moreOrLessEquals(_lastLine(tester, 'One\nTwo'), epsilon: .01),
    );
  });

  testWidgets('a field shown at half the size its words are laid out in', (
    tester,
  ) async {
    for (final words in ['One', 'One\nTwo\nThree']) {
      await tester.pumpWidget(
        _row(words: words, line: 40, above: 11, under: 3, shown: .5),
      );
      // The caret stands on whole pixels, which are half as large here.
      expect(
        tester.getCenter(find.byKey(_button)).dy,
        moreOrLessEquals(_lastLine(tester, words), epsilon: .26),
      );
    }
  });

  testWidgets('letters set for the eye leave the button at the field', (
    tester,
  ) async {
    // They stand .7 over the middle of the field.
    for (final words in ['One', 'One\nTwo\nThree']) {
      await tester.pumpWidget(
        _row(words: words, line: 22, above: 6.3, under: 7.7, high: 36),
      );
      final button = tester.getRect(find.byKey(_button));
      final row = tester.getRect(find.byType(FieldAndButton));
      expect(button.bottom, moreOrLessEquals(row.bottom, epsilon: .01));
      if (words == 'One') expect(button.top, row.top);
    }
  });

  testWidgets('on a grid the button moves by whole squares', (tester) async {
    // The line's middle is 30.5 from the top: the button would stand at 10.5.
    await tester.pumpWidget(_row(words: 'One', above: 20.5));
    expect(tester.getTopLeft(find.byKey(_button)).dy, 10.5);
    await tester.pumpWidget(_row(words: 'One', above: 20.5, grain: 2));
    expect(tester.getTopLeft(find.byKey(_button)).dy, 10);
  });

  testWidgets('the button moves along as lines are written', (tester) async {
    await tester.pumpWidget(_row(words: 'One'));
    final field = tester.widget<EditableText>(find.byType(EditableText));
    final before = tester.getCenter(find.byKey(_button)).dy;
    field.controller.text = 'One\nTwo\nThree';
    await tester.pump();
    // Two lines of 20 more.
    expect(
      tester.getCenter(find.byKey(_button)).dy,
      moreOrLessEquals(before + 30, epsilon: .01),
    );
    expect(
      tester.getCenter(find.byKey(_button)).dy,
      moreOrLessEquals(_lastLine(tester, 'One\nTwo\nThree'), epsilon: .01),
    );
  });
}
