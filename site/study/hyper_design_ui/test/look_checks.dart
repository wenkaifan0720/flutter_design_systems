import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_hyper_design/stint_hyper_design.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is HyperOS's own on the pages: Today is a weather page, every other place
// white groups. On the documentation's drawn phone its island holds what runs.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintHyperDesign(launch: launch, repository: repository),
    loadFonts: hyperLoadFonts,
  );
  checkEnds(studio, design: 'hyper_design_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  // The phone that the documentation draws, with its own island.
  const place = Rect.fromLTWH(138, 14, 126, 37);
  final grown = <bool>[];
  final drawnPhone = StudioTester(
    (launch, repository) => StintIsland(
      place: place,
      onGrown: grown.add,
      child: StintHyperDesign(launch: launch, repository: repository),
    ),
    loadFonts: hyperLoadFonts,
  );

  Future<void> onPhone(
    WidgetTester tester,
    String query, [
    StudioTester? app,
  ]) async {
    const room = FakeViewPadding(top: 62, bottom: 34);
    tester.view
      ..padding = room
      ..viewPadding = room;
    await (app ?? drawnPhone).open(tester, query);
  }

  // A team in which nothing runs.
  StintRepository resting() =>
      StintRepository(empty: true, clock: () => studyMorning);

  Finder island() => find.byWidgetPredicate(
    (widget) => widget is HyperPopover && widget.width == 344,
  );
  Finder runs(StintWords w) => find.bySemanticsLabel(
    RegExp('^${w.runningTimer}.*${w.atWorkNow}|^${w.atWorkNow}'),
  );

  // Until all is still an agent would be through with its work.
  Future<void> moment(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
  }

  HyperBackdrop? sky(WidgetTester tester) =>
      tester.widget<HyperScaffold>(find.byType(HyperScaffold)).backdrop;

  testWidgets('Today stands in the sky and says itself what runs', (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width);
      final before = sky(tester);
      expect(before, isNotNull);
      expect(find.text('01:42:00'), findsOneWidget);
      expect(island(), findsNothing);
      // One sky all the time: another one would come in over it.
      await tester.tap(find.text(w.stopTimer));
      await moment(tester);
      expect(identical(sky(tester), before), isTrue);
      await studio.open(tester, 'page=tasks', width: width);
      expect(sky(tester), isNull);
    }
    await onPhone(tester, 'page=today');
    expect(island(), findsNothing);
    expect(grown, isEmpty);
  });

  testWidgets('a palette is another light in the sky', (tester) async {
    final shades = <Color>{};
    for (final palette in ['blue', 'orange', 'violet', 'graphite']) {
      for (final theme in ['light', 'night']) {
        await studio.open(tester, 'page=today&palette=$palette&theme=$theme');
        shades.add(sky(tester)!.shade!);
      }
    }
    expect(shades, hasLength(8));
  });

  testWidgets(
    'without the drawn phone there is no island, and no room for it',
    (tester) async {
      Future<Rect> title(
        String query,
        double width, [
        StintRepository? team,
      ]) async {
        await studio.open(
          tester,
          query,
          width: width,
          height: width < 600 ? 874 : 900,
          repository: team,
        );
        expect(island(), findsNothing, reason: '$query at ${width.round()}');
        expect(runs(w), findsNothing, reason: '$query at ${width.round()}');
        return tester.getRect(find.text(w.nameOf(Place.time)).first);
      }

      for (final theme in ['day', 'night']) {
        for (final width in [402.0, 834.0, 1440.0]) {
          // The timer and the agents run, and in an empty team nothing does.
          final page = await title('page=time&theme=$theme', width);
          final still = await title('page=time&theme=$theme', width, resting());
          expect(page.top, still.top, reason: '$theme at ${width.round()}');
        }
      }
    },
  );

  testWidgets("the island grows out of the drawn phone's own", (tester) async {
    for (final lang in StintLanguage.values) {
      final w = StintWords(lang);
      grown.clear();
      await onPhone(tester, 'page=tasks&lang=${lang.name}');
      await moment(tester);
      expect(grown.last, isTrue);
      // The page begins where it does without the phone's island.
      final title = tester.getRect(find.text(w.nameOf(Place.tasks)).first);
      await onPhone(tester, 'page=tasks&lang=${lang.name}', studio);
      expect(tester.getRect(find.text(w.nameOf(Place.tasks)).first), title);
      await onPhone(tester, 'page=tasks&lang=${lang.name}');
      await moment(tester);
      expect(runs(w), findsOneWidget);
      // Round the phone's own and as high, between its clock and its battery.
      final black = tester.getRect(
        find.descendant(of: island(), matching: find.byType(HyperSurface)),
      );
      expect((black.top, black.bottom), (place.top, place.bottom));
      expect(black.left, inInclusiveRange(97, place.left - 20));
      expect(black.right, inInclusiveRange(place.right + 20, 332));
      final time = tester.getRect(
        find.descendant(of: island(), matching: find.textContaining(':')),
      );
      expect(time.left, greaterThanOrEqualTo(place.right));
      expect(time.right, lessThan(black.right));
      expect(tester.takeException(), isNull);
    }
    // Nothing runs in an empty team: the phone's own stays as it is.
    grown.clear();
    await drawnPhone.open(tester, 'page=tasks', repository: resting());
    expect(grown, isNot(contains(true)));
    expect(island(), findsNothing);
  });

  testWidgets('the timer stops in the island, from any page', (tester) async {
    await onPhone(tester, 'page=projects');
    await tester.tap(island());
    await moment(tester);
    expect(find.text('Proof the studio map'), findsOneWidget);
    // One card for all that runs, in the middle of the screen.
    expect(find.text(w.atWorkNow), findsOneWidget);
    expect(
      tester.getRect(find.widgetWithText(HyperButton, w.today)).left +
          tester.getRect(find.widgetWithText(HyperButton, w.stopTimer)).right,
      moreOrLessEquals(402, epsilon: 1),
    );
    await tester.tap(find.text(w.stopTimer));
    await moment(tester);
    // The agents go on.
    expect(island(), findsOneWidget);
    expect(
      find.descendant(of: island(), matching: find.textContaining(':')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("the island opens an agent's task", (tester) async {
    await onPhone(tester, 'page=time');
    await tester.tap(island());
    await moment(tester);
    await tester.tap(find.text('Add up November'));
    await moment(tester);
    expect(find.text(w.taskDetail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the island covers nothing', (tester) async {
    for (final lang in ['en', 'es', 'ar']) {
      for (final page in [
        'tasks',
        'tasks&layout=list',
        'detail',
        'projects',
        'project&id=guide',
        'chat&id=quill',
        'time',
        'settings',
      ]) {
        await onPhone(tester, 'page=$page&lang=$lang');
        final piece = tester.getRect(
          find.descendant(of: island(), matching: find.byType(HyperSurface)),
        );
        for (final words in tester.widgetList(find.byType(RichText))) {
          final finder = find.byWidget(words);
          if (find
              .ancestor(of: finder, matching: island())
              .evaluate()
              .isNotEmpty) {
            continue;
          }
          // What has scrolled away isn't there.
          var at = tester.getRect(finder);
          for (final view
              in find
                  .ancestor(of: finder, matching: find.byType(Scrollable))
                  .evaluate()) {
            final box = view.renderObject! as RenderBox;
            at = at.intersect(box.localToGlobal(Offset.zero) & box.size);
          }
          if (at.isEmpty || at.width < 0 || at.height < 0) continue;
          expect(
            at.overlaps(piece.deflate(1)),
            isFalse,
            reason:
                '$page in $lang: '
                '"${(words as RichText).text.toPlainText()}" under it',
          );
        }
      }
    }
  });

  testWidgets(
    'the week has a line for each day until today, with when the work '
    'was done',
    (tester) async {
      await studio.open(tester, 'page=today', width: 402, height: 2400);
      Finder inWeek(String words) => find.descendant(
        of: find.widgetWithText(HyperCard, w.hoursThisWeek),
        matching: find.text(words),
      );
      for (final (day, from, to) in [
        ('Mon', '09:00', '14:30'),
        ('Thu', '09:00', '16:15'),
        (w.today, '07:00', '09:45'),
      ]) {
        final line = tester.getRect(inWeek(day));
        for (final hour in [from, to]) {
          expect(
            tester
                .widgetList(inWeek(hour))
                .map((text) => tester.getRect(find.byWidget(text)).center.dy),
            contains(moreOrLessEquals(line.center.dy, epsilon: 3)),
            reason: '$day $hour',
          );
        }
      }
      expect(find.text('Sat'), findsNothing);
    },
  );

  // It was grey on the grey page, over a white one.
  testWidgets('the two fields of a new chat are of one ground', (tester) async {
    await studio.open(tester, 'page=chat&id=new');
    Color? groundOf(HyperStyle? style) =>
        style?.backgroundColor?.resolve(const {});
    final to = tester.widget<HyperTagInput<String>>(
      find.byType(HyperTagInput<String>),
    );
    final message = tester.widget<HyperTextField>(
      find.byType(HyperTextField).last,
    );
    expect(groundOf(to.style), isNotNull);
    expect(groundOf(to.style), groundOf(message.style));
  });

  testWidgets('every day has its bar over the same hours', (tester) async {
    for (final page in ['today', 'time']) {
      for (final width in [402.0, 834.0, 1440.0]) {
        await studio.open(tester, 'page=$page', width: width, height: 2400);
        final bars = [
          for (final bar in tester.widgetList(
            find.byWidgetPredicate(
              (widget) => '${widget.runtimeType}' == '_DayBar',
            ),
          ))
            tester.getRect(find.byWidget(bar)).width,
        ]..sort();
        expect(bars, hasLength(5), reason: '$page at ${width.round()}');
        expect(
          bars.last,
          moreOrLessEquals(bars.first, epsilon: 1),
          reason: '$page at ${width.round()}',
        );
      }
    }
  });
}
