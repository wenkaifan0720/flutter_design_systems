import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_carbon/stint_carbon.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Carbon's own on the pages: one console, whose header says what runs, and
// tables whose rows stand under the names of their columns and go by the one that
// is pressed.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintCarbon(launch: launch, repository: repository),
    loadFonts: carbonLoadFonts,
  );

  checkEnds(studio, design: 'carbon_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  double start(WidgetTester tester, String words) =>
      tester.getTopLeft(find.text(words).first).dx;

  testWidgets('a cell begins where the name of its column does', (
    tester,
  ) async {
    for (final (page, pairs) in [
      (
        'tasks&layout=list',
        [
          (w.project, 'Workshop series'),
          (w.status, 'In work'),
          (w.due, r'^Nov\s21'),
        ],
      ),
      ('projects', [(w.due, r'^Nov\s28')]),
      ('time', [(w.timeOfDay, '09:00.11:15')]),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440, height: 1400);
      for (final (head, cell) in pairs) {
        final table = find.textContaining(RegExp(cell)).evaluate().map((e) {
          return tester.getTopLeft(find.byElementPredicate((o) => o == e)).dx;
        });
        final heads = find.text(head).evaluate().map((e) {
          return tester.getTopLeft(find.byElementPredicate((o) => o == e)).dx;
        });
        // A status has its sign before the word.
        final before = head == w.status ? 24 : 0;
        expect(
          table.any(
            (at) => heads.any((from) => (at - before - from).abs() < 1),
          ),
          isTrue,
          reason: '$cell under $head on $page',
        );
      }
    }
  });

  testWidgets('a press on the name of a column puts the rows in its order', (
    tester,
  ) async {
    Future<void> by(String column) async {
      await tester.tap(
        find.bySemanticsLabel([w.sort, column].join(w.listSeparator)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }

    double top(String words) => tester.getTopLeft(find.text(words).last).dy;

    await studio.open(tester, 'page=projects', width: 1440);
    expect(top('Workshop series'), greaterThan(top('Field guide')));
    await by(w.name);
    expect(top('Open studio'), greaterThan(top('Field guide')));
    await by(w.name);
    expect(top('Workshop series'), lessThan(top('Field guide')));

    await studio.open(tester, 'page=tasks&layout=list', width: 1440);
    expect(find.text(w.today), findsWidgets);
    await by(w.title);
    expect(top('Add up November'), lessThan(top('Check the plant names')));

    await studio.open(tester, 'page=time', width: 1440, height: 1400);
    final days = [
      for (final day in [16, 20]) 'Nov\\s$day',
    ];
    double day(String day) =>
        tester.getTopLeft(find.textContaining(RegExp('$day\$'))).dy;
    expect(day(days[1]), lessThan(day(days[0])));
    await by(w.date);
    expect(day(days[1]), greaterThan(day(days[0])));
  });

  testWidgets('what runs is in the header, once, and leads to the timer', (
    tester,
  ) async {
    final said = [w.runningTimer, 'Proof the studio map'].join(w.listSeparator);
    for (final page in ['tasks', 'projects', 'time', 'chats']) {
      for (final width in [402.0, 834.0, 1440.0]) {
        await studio.open(tester, 'page=$page', width: width);
        expect(
          find.bySemanticsLabel(said),
          findsOneWidget,
          reason: '$page at $width',
        );
      }
    }
    await tester.tap(find.bySemanticsLabel(said));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(w.greeting), findsOneWidget);
    // Large on Today, it is not said twice there.
    expect(find.bySemanticsLabel(said), findsNothing);
  });

  testWidgets('what one may ask an agent stands in one row on a phone', (
    tester,
  ) async {
    await studio.open(tester, 'page=chat&id=pin', width: 360);
    final offers = find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.widgetWithIcon(CarbonButton, CarbonIcons.pin),
    );
    expect(offers, findsAtLeast(2));
    expect({for (final each in offers.evaluate()) each.size!.height}, {48});
  });

  for (final (width, counted) in [(402.0, true), (360.0, false)]) {
    testWidgets('a phone has its four stages in one line, ${width.round()}', (
      tester,
    ) async {
      await studio.open(tester, 'page=tasks', width: width);
      Finder stage(Stage stage) => find.descendant(
        of: find.byType(CarbonTabBar<int>).first,
        matching: find.textContaining(RegExp('^${w.taskStage(stage)}')),
      );
      for (final each in Stage.values) {
        final said = tester.widget<Text>(stage(each)).data!;
        expect(said.contains(RegExp(r'\d')), counted, reason: said);
      }
      // The first begins and the last ends where the page does.
      final room = tester.getRect(stage(Stage.todo)).left - 16;
      expect(room, greaterThanOrEqualTo(8));
      expect(
        tester.getRect(stage(Stage.done)).right + room,
        moreOrLessEquals(width - 16, epsilon: 1),
      );
    });
  }

  testWidgets('a phone shows on its first screen that the timer runs', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 402);
    final said = [w.runningTimer, 'Proof the studio map'].join(w.listSeparator);
    expect(tester.getRect(find.bySemanticsLabel(said)).bottom, lessThan(160));
    await tester.tap(find.bySemanticsLabel(said));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(start(tester, w.stopTimer), greaterThan(0));
    expect(tester.getRect(find.text(w.stopTimer)).bottom, lessThan(874));
  });

  testWidgets(
    'a dialog has one way to close it and its form\'s end for a foot',
    (tester) async {
      await studio.open(tester, 'page=time', width: 1440);
      await tester.tap(find.bySemanticsLabel(w.addEntry).first);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      final dialog = tester.getRect(find.byType(CarbonDialog));
      Finder key(String name) => find.descendant(
        of: find.byType(CarbonDialog),
        matching: find.bySemanticsLabel(name),
      );
      expect(key(w.close), findsOneWidget);
      final no = tester.getRect(key(w.cancel)),
          yes = tester.getRect(key(w.addEntry).last);
      expect(no.left, moreOrLessEquals(dialog.left, epsilon: 2));
      expect(yes.right, moreOrLessEquals(dialog.right, epsilon: 2));
      expect(yes.bottom, moreOrLessEquals(dialog.bottom, epsilon: 2));
      expect(no.width, moreOrLessEquals(yes.width, epsilon: 2));
      // Without a note it says what is missing, and with one it is in the week.
      await tester.tap(key(w.addEntry).last);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CarbonDialog), findsOneWidget);
      await tester.enterText(
        find.byType(EditableText).last,
        'Called the printer',
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(key(w.addEntry).last);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(CarbonDialog), findsNothing);
      expect(find.text('Called the printer'), findsOneWidget);
    },
  );

  testWidgets('the key of the side navigation says what it does next', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    final said = RawWidgetsLocalizations.of(tester.element(find.text('Stint')));
    await tester.tap(find.bySemanticsLabel(said.hideSidebarTooltip).first);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel(said.hideSidebarTooltip), findsNothing);
    expect(find.bySemanticsLabel(said.showSidebarTooltip), findsWidgets);
  });
}
