import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_minimal/stint_minimal.dart';

void main() {
  const w = StintWords();

  Future<void> open(
    WidgetTester tester,
    String query, {
    double width = 390,
    StintRepository? repo,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StintMinimal(
        key: UniqueKey(),
        launch: StintLaunch.fromUri(Uri.parse('https://stint.example/?$query')),
        repository: repo ?? StintRepository(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final width in [390.0, 820.0, 1440.0]) {
    for (final (name, options) in [
      ('day', ''),
      ('Arabic night at 200%', '&lang=ar&theme=night&scale=2'),
      ('German at 150%', '&lang=de&scale=1.5'),
      ('Japanese, compact', '&lang=ja&density=compact'),
    ]) {
      testWidgets('The report, comments and target fit $width, $name', (
        tester,
      ) async {
        for (final page in ['time', 'report', 'comments', 'settings']) {
          await open(tester, 'page=$page$options', width: width);
          expect(tester.takeException(), isNull, reason: page);
        }
      });
    }
  }

  testWidgets('The timesheet and the report hold with no work logged', (
    tester,
  ) async {
    for (final width in [390.0, 1440.0]) {
      for (final page in ['time', 'report']) {
        await open(
          tester,
          'page=$page',
          width: width,
          repo: StintRepository(empty: true),
        );
        expect(tester.takeException(), isNull, reason: page);
      }
      expect(find.text(w.noMeasuredTasks, skipOffstage: false), findsOneWidget);
      expect(find.text(w.withinEstimate, skipOffstage: false), findsNothing);
    }
  });

  testWidgets('A phone unfolds the latest day, a wide window every day', (
    tester,
  ) async {
    const latest = 'Check the evening lighting',
        earlier = 'Proof the studio map';
    await open(tester, 'page=time');
    expect(find.text(latest), findsOneWidget);
    expect(find.text(earlier), findsNothing);
    final monday = find.textContaining(w.dayHeading(DateTime(2026, 11, 16)));
    await tap(tester, monday);
    expect(find.text(earlier), findsOneWidget);
    expect(find.text(latest), findsOneWidget);
    await open(tester, 'page=time', width: 1440);
    expect(find.text(latest), findsOneWidget);
    expect(find.text(earlier), findsOneWidget);
  });

  testWidgets('Arrow keys walk the days and Enter folds one', (tester) async {
    await open(tester, 'page=time', width: 1440);
    final days = find.byType(MinimalDisclosure);
    Focus.of(
      tester.element(
        find.descendant(of: days.first, matching: find.byType(Text)).first,
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    // Thursday is folded, and Friday still open.
    expect(find.text('Pack the welcome table'), findsNothing);
    expect(find.text('Check the evening lighting'), findsOneWidget);
  });

  testWidgets('The gauge reads the week against the target, which the ruler '
      'sets', (tester) async {
    await open(tester, 'page=settings');
    final ruler = tester.widget<MinimalRulerPicker>(
      find.byType(MinimalRulerPicker),
    );
    expect(ruler.value, 20);
    ruler.onChanged!(15);
    await tester.pumpAndSettle();
    await tap(tester, find.text(w.time).last);
    final gauge = tester.widget<MinimalGauge>(find.byType(MinimalGauge));
    expect(gauge.semanticValue, '15h 45m of 15h');
    expect(gauge.value, gauge.max, reason: 'a week past its target is full');
    expect(find.text('45m over your target'), findsOneWidget);
  });

  testWidgets('An entry starts at one day and time, and its day unfolds', (
    tester,
  ) async {
    final repo = StintRepository();
    await open(tester, 'page=time', repo: repo);
    await tap(tester, find.text(w.addEntry).first);
    final start = find.byType(MinimalDateTimePicker);
    tester.widget<MinimalDateTimePicker>(start).onChanged!(null);
    await tester.pumpAndSettle();
    final save = find.widgetWithText(MinimalButton, w.addEntry).last;
    await tap(tester, save);
    expect(find.text(w.startError), findsWidgets);
    expect(repo.snapshot.entries.length, 20);
    tester.widget<MinimalDateTimePicker>(start).onChanged!(
      DateTime(2026, 11, 17, 16),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Sort the plates');
    await tap(tester, save);
    final entry = repo.snapshot.entries.last;
    expect(entry.date, DateTime(2026, 11, 17));
    expect((entry.start, entry.end), (16 * 60, 17 * 60));
    expect(find.text('Sort the plates'), findsOneWidget);
  });

  testWidgets('Filters take several projects and people, a chip for each', (
    tester,
  ) async {
    await open(tester, 'page=tasks');
    await tap(tester, find.textContaining(w.filters).first);
    for (final name in ['Open studio', 'Field guide', 'Maya Reed']) {
      await tap(
        tester,
        find
            .descendant(
              of: find.byType(MinimalCheckboxGroup<String>),
              matching: find.text(name),
            )
            .first,
      );
    }
    await tap(tester, find.text(w.apply));
    final chips = find.byType(MinimalChip);
    expect(chips, findsNWidgets(4));
    expect(find.text('${w.filters} (4)'), findsOneWidget);
    await tap(tester, find.widgetWithText(MinimalChip, 'Field guide'));
    expect(chips, findsNWidgets(3));
    expect(find.text('${w.filters} (3)'), findsOneWidget);
  });

  testWidgets('The selection toolbar is off until a row is picked, and folds '
      'what a phone has no room for', (tester) async {
    final repo = StintRepository();
    await open(tester, 'page=tasks', repo: repo);
    await tap(tester, find.text(w.select));
    final done = find.widgetWithText(MinimalButton, w.complete);
    expect(tester.widget<MinimalButton>(done).onPressed, isNull);
    await tap(tester, find.text('Proof the studio map'));
    expect(find.text(w.selected(1)), findsOneWidget);
    expect(tester.widget<MinimalButton>(done).onPressed, isNotNull);
    await tap(
      tester,
      find.byWidgetPredicate(
        (v) => v is MinimalMenu && v.semanticLabel == w.more,
      ),
    );
    await tap(tester, find.text(w.delete).hitTestable().last);
    expect(repo.snapshot.tasks.length, 39);
  });

  testWidgets('A comment is sent and joins the thread', (tester) async {
    final repo = StintRepository();
    await open(tester, 'page=detail', repo: repo);
    await tap(tester, find.text(w.comments));
    expect(find.byType(MinimalMessageBubble), findsNWidgets(3));
    await tester.enterText(find.byType(EditableText).last, 'On the map now.');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.byType(MinimalMessageBubble), findsNWidgets(4));
    expect(repo.snapshot.comments.last.text.$1, 'On the map now.');
    // The form's edits are kept while the comments show.
    await tap(tester, find.text(w.details));
    expect(find.text(w.save), findsOneWidget);
  });

  testWidgets('A task with no comments says so', (tester) async {
    await open(tester, 'page=tasks');
    await tap(tester, find.text('Confirm the print workshop'));
    await tap(tester, find.text(w.comments));
    expect(find.text(w.noComments), findsOneWidget);
  });

  testWidgets('The palette starts the tour from any place; Escape ends it', (
    tester,
  ) async {
    await open(tester, 'page=settings', width: 1440);
    expect(find.text(w.tour.first.$1), findsNothing);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    await tap(tester, find.text(w.takeTour).hitTestable().last);
    for (final (i, (title, _)) in w.tour.indexed) {
      expect(find.text(title).hitTestable(), findsWidgets, reason: title);
      if (i < w.tour.length - 1) {
        await tap(tester, find.text('Next'));
      }
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text(w.tour.last.$1), findsNothing);
    expect(find.text(w.greeting), findsOneWidget);
  });

  testWidgets('A screen reader hears the report in hours and minutes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester, 'page=report', width: 1440);
    expect(find.bySemanticsLabel(RegExp(w.hoursWorked)), findsWidgets);
    expect(find.bySemanticsLabel(RegExp(w.estimateAndActual)), findsWidgets);
    final spoken = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.getSemanticsData())
        .map((data) => '${data.label} ${data.value}')
        .join('\n');
    expect(spoken, contains('Week total 15h 45m, up 1h 15m'));
    expect(spoken, contains('Average day 3h 9m'));
    expect(spoken, contains('Mon 2h 30m, Tue 3h'));
    expect(spoken, contains('Within estimate: 6 of 10 finished tasks'));
    final heat = tester.widget<MinimalHeatmap>(find.byType(MinimalHeatmap));
    expect(heat.values!.length, 7);
    expect(heat.columnLabels!.first, '07:00');
    handle.dispose();
  });
}
