import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Nothing's own on the pages: a home screen whose squares lie on one
// grid, and agents as glyphs of dots that play while they work.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintNothing(launch: launch, repository: repository),
    loadFonts: nothingLoadFonts,
  );

  checkEnds(studio, design: 'nothing_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);

  // The glyphs in sight, by whether they play.
  Iterable<bool> glyphs(WidgetTester tester) => [
    for (final paint in tester.widgetList<CustomPaint>(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            '${widget.painter.runtimeType}' == '_GlyphPainter',
      ),
    ))
      (paint.painter! as dynamic).beat != null,
  ];

  testWidgets('the first squares of Today are as wide as each other, and as '
      'high as they are wide', (tester) async {
    for (final (width, across) in [(402.0, 2), (834.0, 4), (1440.0, 4)]) {
      await studio.open(tester, 'page=today', width: width, height: 3000);
      final dial = tester.getRect(find.byType(NothingGauge).first);
      final task = tester.getRect(
        find
            .ancestor(
              of: find.text(w.runningTimer.toUpperCase()),
              matching: find.byType(NothingCard),
            )
            .first,
      );
      expect(dial.width, dial.height, reason: 'at $width');
      expect(task.height, greaterThanOrEqualTo(task.width), reason: '$width');
      expect(task.left, greaterThan(dial.right), reason: 'at $width');
      final day = tester.getRect(
        find
            .ancestor(
              of: find.text(w.today.toUpperCase()),
              matching: find.byType(NothingCard),
            )
            .first,
      );
      expect(day.width, task.width, reason: 'at $width');
      expect(day.top == task.top, across == 4, reason: 'at $width');
    }
  });

  // The red alone comes to 2.9:1 on a dark card.
  testWidgets('what is over its estimate can be read in the dark', (
    tester,
  ) async {
    await studio.open(tester, 'page=today&theme=night');
    final over = tester.widget<Text>(find.textContaining('over the').first);
    double light(Color color) => color.computeLuminance() + .05;
    expect(
      light(over.style!.color!) / light(NothingColors.dark.card),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('on a phone the dial is as high as the card beside it', (
    tester,
  ) async {
    for (final lang in ['en', 'es', 'zh', 'ar']) {
      await studio.open(tester, 'page=today&lang=$lang', width: 402);
      final words = StintWords(StintLanguage.values.byName(lang));
      final dial = tester.getRect(find.byType(NothingGauge).first);
      final round = tester.getRect(
        find
            .ancestor(
              of: find.byType(NothingGauge).first,
              matching: find.byType(NothingCard),
            )
            .first,
      );
      final task = tester.getRect(
        find
            .ancestor(
              of: find.bySemanticsLabel(words.switchTask),
              matching: find.byType(NothingCard),
            )
            .first,
      );
      expect(dial.width, dial.height, reason: lang);
      expect(round.top, moreOrLessEquals(task.top, epsilon: .5), reason: lang);
      expect(
        round.bottom,
        moreOrLessEquals(task.bottom, epsilon: .5),
        reason: lang,
      );
    }
  });

  // It marked Today there.
  testWidgets('in Settings no place of the bar is marked', (tester) async {
    await studio.open(tester, 'page=settings', width: 834);
    final bar = tester.widget<NothingScaffold>(find.byType(NothingScaffold));
    expect(bar.selectedIndex, -1);
    await studio.open(tester, 'page=time', width: 834);
    final time = tester.widget<NothingScaffold>(find.byType(NothingScaffold));
    expect(time.destinations[time.selectedIndex].label, w.nameOf(Place.time));
  });

  testWidgets('the open row of the side list stands whole in sight', (
    tester,
  ) async {
    await studio.open(tester, 'page=chat&id=new', width: 1440, height: 900);
    final row = tester.getRect(
      find
          .ancestor(
            of: find.text(w.newChat).first,
            matching: find.byType(NothingListTile),
          )
          .first,
    );
    final list = tester.getRect(
      find
          .ancestor(
            of: find.text(w.newChat).first,
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    expect(row.bottom, lessThanOrEqualTo(list.bottom - 15));
  });

  testWidgets('a glyph plays while its agent works, and rests with it', (
    tester,
  ) async {
    // Pin waits for an answer; the others are at work.
    await studio.open(tester, 'page=chat&id=pin', width: 402);
    expect(glyphs(tester), isNot(contains(true)));
    await studio.open(tester, 'page=chats', width: 402);
    expect(glyphs(tester).where((plays) => plays), hasLength(2));

    // In a talk only the answer that is on its way.
    await studio.open(tester, 'page=chat&id=pin', width: 402);
    await write(tester, w.messageTo('Pin'), 'Remind Leo of the captions');
    await press(tester, w.send);
    expect(glyphs(tester), contains(true));
    await letWork(tester);
    expect(glyphs(tester), isNot(contains(true)));
  });

  testWidgets('under Reduce Motion no glyph plays', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await studio.open(tester, 'page=chats', width: 402);
    expect(glyphs(tester), isNotEmpty);
    expect(glyphs(tester), isNot(contains(true)));
  });
}
