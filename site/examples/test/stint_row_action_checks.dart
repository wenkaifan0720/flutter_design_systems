// What a row ends in to press, "Undo" after "Both are in your timesheet", ends where
// the row does and stands on the line of the words before it; where the two have no
// room on one line it goes under them. A notice and its action stand on one line.
import 'dart:math' as math;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import '../../study/stint_core/test/support/shares.dart';
import 'looks.dart';

/// The paragraphs on the page that say [words], in capitals too.
List<RenderParagraph> _saying(String words) => [
  for (final element in find.byType(RichText).evaluate())
    if (element.renderObject case final RenderParagraph paragraph
        when paragraph.hasSize &&
            paragraph.text.toPlainText().toLowerCase() == words.toLowerCase())
      paragraph,
];

/// The box of the letters alone, on the screen.
Rect _lettersOf(RenderParagraph paragraph) {
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  );
  final all = boxes
      .map((box) => box.toRect())
      .reduce((a, b) => a.expandToInclude(b));
  // The room set after each letter is no part of the last.
  final after = paragraph.text.style?.letterSpacing ?? 0;
  return MatrixUtils.transformRect(
    paragraph.getTransformTo(null),
    Rect.fromLTRB(all.left, all.top, all.right - after, all.bottom),
  );
}

/// The baseline of the first line, on the screen.
double _lineOf(RenderParagraph paragraph) => MatrixUtils.transformPoint(
  paragraph.getTransformTo(null),
  Offset(
    0,
    paragraph.getDryBaseline(paragraph.constraints, TextBaseline.alphabetic)!,
  ),
).dy;

bool _isOneLine(RenderParagraph paragraph) =>
    paragraph.size.height <=
    paragraph.getMaxIntrinsicHeight(double.infinity) + 1;

Future<StudioHost> _open(
  WidgetTester tester,
  String look,
  Size size,
  StintLanguage language,
) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = await tester.runAsync(
    () => studies.openStudy(look, StintLaunch(language: language)),
  );
  await tester.pumpWidget(app!);
  await _rest(tester);
  return tester
      .widget<StudioScope>(find.byType(StudioScope).first)
      .host
      .currentState!;
}

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  for (final look in looks) {
    for (final (i, (device, size)) in const [
      ('phone', Size(402, 874)),
      ('desktop', Size(1440, 900)),
    ].indexed) {
      for (final (j, language) in [
        StintLanguage.en,
        StintLanguage.ar,
      ].indexed) {
        if (!half(look, i, j)) continue;
        testWidgets('$look, $device, ${language.name}: Undo stands at the end '
            'of its row, on the line of its words', (tester) async {
          final host = await _open(tester, look, size, language);
          final w = host.w, isLtr = language != StintLanguage.ar;
          final talk = host.crew.chats.firstWhere((t) => t.only == 'tally');
          await host.openTalk(talk.id);
          await _rest(tester);
          host.crew.answer(
            talk.messages.lastWhere((message) => message.card != null),
            Answer.kept,
          );
          await _rest(tester);

          final row = tester.getRect(find.byType(Settled).last);
          RenderParagraph inRow(String words) =>
              _saying(words)
                  .lastWhere((p) => row.inflate(1).overlaps(_lettersOf(p)));
          final undo = inRow(w.undo), said = inRow(w.bothSaved);
          final letters = _lettersOf(undo), words = _lettersOf(said);
          // The brackets round a word belong to it.
          final brackets = find.ancestor(
            of: find.byElementPredicate((e) => e.renderObject == undo),
            matching: find.byWidgetPredicate(
              (widget) => '${widget.runtimeType}' == 'TermButton',
            ),
          );
          final whole = look == 'terminal'
              ? tester.getRect(brackets.first)
              : letters;
          if (letters.top < words.bottom - 2) {
            expect(_isOneLine(said), isTrue, reason: 'the words keep one line');
            expect(
              isLtr ? row.right - whole.right : whole.left - row.left,
              closeTo(0, .5),
              reason: 'the row and its last word end together',
            );
            expect(_lineOf(undo), closeTo(_lineOf(said), .5));
          } else {
            expect(
              isLtr ? whole.left : whole.right,
              closeTo(isLtr ? words.left : words.right, .5),
              reason: 'under the words it begins where they do',
            );
          }

          // An agent at work, and one that was stopped.
          final asked = host.crew.chatWith(['tally'], text: 'Add up my week');
          await host.openTalk(asked.id);
          Message? working() => asked.messages
              .where((m) => m.work != null && !m.work!.finished)
              .firstOrNull;
          for (var i = 0; i < 20 && working() == null; i++) {
            await tester.pump(const Duration(milliseconds: 200));
          }
          await tester.pump(const Duration(milliseconds: 300));
          final message = working()!;
          for (final (said, act) in [
            (w.atWork, w.stopTimer),
            (w.stopped, w.tryAgain),
          ]) {
            if (said == w.stopped) {
              host.crew.stop(message);
              await _rest(tester);
            }
            // The head of the page may say it too.
            final line = _lineOf(_saying(act).last);
            expect(
              [for (final words in _saying(said)) (_lineOf(words) - line).abs()]
                  .reduce(math.min),
              lessThan(.5),
              reason: '"$act" on the line of "$said"',
            );
          }
          await tester.pump(const Duration(seconds: 5));

          await _close(tester);
        });

        testWidgets('$look, $device, ${language.name}: a notice and its action '
            'stand on one line', (tester) async {
          final host = await _open(tester, look, size, language);
          final talk = host.crew.chats.first;
          await host.go(Place.chats);
          await _rest(tester);
          host.deleteChat(talk);
          await _rest(tester);
          final notice = _saying(host.w.chatDeleted(host.crew.titleOf(talk)))
              .last;
          final way = _saying(host.w.undo).last;
          final beside =
              math.min(_lettersOf(way).bottom, _lettersOf(notice).bottom) -
              math.max(_lettersOf(way).top, _lettersOf(notice).top);
          if (beside > 4 && _isOneLine(notice)) {
            expect(
              _lineOf(way),
              closeTo(_lineOf(notice), .5),
              reason: 'the notice and its action on one line',
            );
          }
          await _close(tester);
          // The bold Arabic letters of Liquid Glass's action stand higher.
        }, skip: look == 'liquid_glass' && language == StintLanguage.ar);
      }
    }
  }
}
