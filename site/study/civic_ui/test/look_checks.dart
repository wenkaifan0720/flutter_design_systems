import 'dart:math' as math;

import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_civic/fonts.dart';
import 'package:stint_civic/stint_civic.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Civic's own on the pages: one question at a time, with its number,
// and what was answered stays with the way to change it.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintCivic(launch: launch, repository: repository),
    loadFonts: loadCivicSiteFonts,
  );
  final print = w.questionOn(CardKind.print);
  final names = w.questionOn(CardKind.names);

  /// Which of the answers' buttons are there.
  List<String> answers() => [
    for (final answer in [w.sendNow, w.keep, w.saveBoth])
      if (control(answer).evaluate().isNotEmpty) answer,
  ];

  checkEnds(studio, design: 'civic_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);

  testWidgets('the list at the side says how many questions wait', (
    tester,
  ) async {
    for (final width in [1024.0, 1440.0]) {
      await studio.open(tester, 'page=tasks', width: width);
      final today = tester.getRect(find.text(w.today).first);
      final count = tester.getRect(find.text('3').first);
      expect(count.center.dy, closeTo(today.center.dy, 2), reason: '$width');
    }
  });

  testWidgets('the way to the talk goes under who asks before a name is cut', (
    tester,
  ) async {
    await studio.open(tester, 'page=today&scale=2', width: 402, height: 2000);
    final link = tester.getRect(find.text(w.openTheTalk));
    final asks = find.textContaining(RegExp(r'^Pin · Field\sguide'));
    expect(link.top, greaterThan(tester.getRect(asks).bottom));
  });

  testWidgets('in Arabic the line under a question keeps off who asks', (
    tester,
  ) async {
    const ar = StintWords(StintLanguage.ar);
    await studio.open(tester, 'page=today&lang=ar', width: 402, height: 2000);
    final question = ar.questionOn(CardKind.names);
    final name = tester.renderObject<RenderParagraph>(find.text(question));
    final depth = name
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: question.length),
        )
        .map((box) => name.localToGlobal(Offset(0, box.bottom)).dy)
        .reduce(math.max);
    final asks = tester
        .renderObjectList<RenderParagraph>(find.textContaining('Quill'))
        .map((text) => text.localToGlobal(Offset.zero).dy)
        .where((top) => top > name.localToGlobal(Offset.zero).dy)
        .reduce(math.min);
    expect(asks, greaterThanOrEqualTo(depth + 2));
  });

  testWidgets('the tasks to switch to stand under their own name', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', height: 2000);
    await press(tester, w.switchTask);
    expect(words(tester), contains(w.search));
    expect(words(tester), isNot(contains('Find a page or action')));
  });

  testWidgets('by night a name stands in the middle of Wayfinding’s band', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks&preset=wayfinding&theme=dark');
    final bar = find.byType(CivicTopBar);
    final top = MediaQuery.paddingOf(tester.element(bar)).top;
    final band = tester.getRect(bar);
    final name = find.descendant(of: bar, matching: find.text(w.tasks));
    expect(
      tester.getCenter(name).dy,
      closeTo((band.top + top + band.bottom) / 2, 1),
    );
  });

  for (final width in [402.0, 1440.0]) {
    final at = 'at ${width.round()}';

    testWidgets('one question is open at a time, $at', (tester) async {
      await studio.open(tester, 'page=today', width: width, height: 2000);
      expect(words(tester), contains('Question 1 of 3'));
      expect(answers(), [w.sendNow]);
      await press(tester, starting(names));
      expect(words(tester), contains('Question 2 of 3'));
      expect(answers(), [w.keep]);
      await press(tester, starting(print));
      expect(answers(), [w.sendNow]);
    });

    testWidgets('an answer opens the next question, and stays with the way to '
        'change it, $at', (tester) async {
      await studio.open(tester, 'page=today', width: width, height: 2000);
      expect(words(tester), isNot(contains('Your answers')));
      await press(tester, starting(names));
      await press(tester, w.keep);
      expect(words(tester), contains('Question 1 of 2'));
      expect(answers(), [w.sendNow]);
      expect(words(tester), contains('Your answers'));
      expect(words(tester), contains(w.newNamesStay));
      // The question it was the answer to stands again, and is the open one.
      await press(tester, starting('Change your answer'));
      expect(words(tester), contains('Question 2 of 3'));
      expect(answers(), [w.keep]);
      expect(words(tester), isNot(contains('Your answers')));
    });

    testWidgets('what was asked of somebody else says so until they answer, '
        '$at', (tester) async {
      await studio.open(tester, 'page=today', width: width, height: 2000);
      await press(tester, w.askTrustFirst);
      expect(words(tester), contains(w.askedTheTrust));
      expect(words(tester), isNot(contains(print)));
      await letWork(tester);
      expect(words(tester), contains(print));
      expect(words(tester), isNot(contains(w.askedTheTrust)));
    });
  }
}
