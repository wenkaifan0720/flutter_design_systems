import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_material_expressive/design/theme.dart';
import 'package:stint_material_expressive/stint_material_expressive.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Material 3 Expressive's own on the pages: a timer whose figure grows
// petals, a plan whose figures open, and a menu out of a phone's round button.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintMaterialExpressive(launch: launch, repository: repository),
    loadFonts: expressiveLoadFonts,
  );
  checkEnds(studio, design: 'material_expressive_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);

  // The figures the page has, or is on its way to, the largest first.
  List<ExpressiveMaterialShape> figures(WidgetTester tester) {
    final drawn = [
      for (final spring in find.byType(ExpressiveSpringShape).evaluate())
        if ((spring.widget as ExpressiveSpringShape).value
            case ExpressiveMaterialShapeBorder(:final shape))
          (shape, spring.size!.width),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final (shape, _) in drawn) shape];
  }

  testWidgets('the timer is a flower while it runs, and a circle at rest', (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width, height: 1200);
      expect(figures(tester).first, ExpressiveMaterialShape.cookie9Sided);
      await press(tester, w.stopTimer);
      expect(figures(tester).first, ExpressiveMaterialShape.circle);
      await press(tester, w.startTimer);
      expect(figures(tester).first, ExpressiveMaterialShape.cookie4Sided);
    }
  });

  // Monochrome fills what is chosen with ink. A row whose switch was on was a
  // black bar.
  testWidgets('a row with its switch on is no chosen row', (tester) async {
    for (final style in siteStyles.keys) {
      await studio.open(tester, 'page=settings&preset=$style', height: 1600);
      Color ink(String words) => tester
          .widget<RichText>(
            find
                .descendant(
                  of: find.textContaining(words).first,
                  matching: find.byType(RichText),
                )
                .first,
          )
          .text
          .style!
          .color!;
      expect(
        ink('An agent has a question'),
        ink('The day is over'),
        reason:
            'the words of a switch that is on and of one that is off, $style',
      );
    }
  });

  // "Done" was a sliver at the edge.
  testWidgets('the four stages of the tasks fit on a small phone', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 360);
    final stages = find.byType(ExpressiveSegmentedButton<int>);
    final line = tester.getRect(stages);
    final done = tester.getRect(
      find.descendant(of: stages, matching: find.textContaining(w.done)),
    );
    expect(line.width, moreOrLessEquals(360 - 2 * line.left, epsilon: 3));
    expect(done.right, lessThan(line.right));
  });

  // It lay over the bar's middle: Tasks, Projects and Chats were gone while it
  // showed.
  testWidgets("on a phone what was done is said over the bar's places", (
    tester,
  ) async {
    await studio.open(tester, 'page=today', height: 1600);
    await press(tester, w.keep);
    await tester.pump(const Duration(seconds: 1));
    final said = tester.getRect(find.byType(ExpressiveSnackBar));
    final bar = tester.getRect(find.byType(ExpressiveNavigationBar));
    expect(said.bottom, lessThanOrEqualTo(bar.top));
    final begin = tester.getRect(find.byType(ExpressiveFabMenu));
    expect(said.overlaps(begin), isFalse);
  });

  testWidgets('a task that is checked off opens into a flower', (tester) async {
    await studio.open(tester, 'page=today', width: 1440, height: 1200);
    int open() =>
        figures(tester)
            .where((figure) => figure == ExpressiveMaterialShape.flower)
            .length;
    final before = open();
    await press(tester, starting('Edit the walking route, Field guide'));
    expect(open(), before + 1);
  });

  testWidgets("a phone's round button opens into what can be begun", (
    tester,
  ) async {
    await studio.open(tester, 'page=today');
    await press(tester, w.startNew);
    expect(find.byType(ExpressiveFabMenu), findsOne);
    await press(tester, w.aProject);
    expect(words(tester), contains(w.newProject));
    // The other places begin one thing, with a button named for it.
    for (final (page, begins) in [
      ('tasks', w.newTask),
      ('projects', w.newProject),
      ('time', w.addEntry),
      ('chats', w.newChat),
    ]) {
      await studio.open(tester, 'page=$page');
      expect(control(begins), findsOne, reason: page);
    }
  });

  testWidgets('what one chooses from stands beside what was chosen', (
    tester,
  ) async {
    for (final (page, other) in [
      ('project&id=guide', 'Workshop series'),
      ('chat&id=quill', 'Tally'),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440);
      expect(control(w.back), findsNothing, reason: page);
      await press(tester, starting(other));
      expect(control(starting(other)), findsAtLeast(1), reason: page);
    }
  });
}
