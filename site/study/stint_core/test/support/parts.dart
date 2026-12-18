import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

/// Something an edition's library has no part for.
enum Without {
  dayFolds,
  dayArrows,
  gauge,
  segmentedStart,
  toolbar,
  report,
  tour,

  /// Today's bar of the running time against the estimate, a plan put in
  /// order and the activity as a timeline.
  todayParts,
}

/// Walks what an edition does with its look's parts: the week's target, the
/// entries by day, an entry's start, filters of several choices, the commands
/// on picked tasks, comments, the report and the tour. It finds everything by
/// what a screen reader hears, so it reads the same for every look.
void checkParts({
  required Widget Function(StintLaunch launch, StintRepository repository) app,
  Set<Without> without = const {},
}) {
  const w = StintWords();
  bool has(Without part) => !without.contains(part);

  Future<StintSettings> open(
    WidgetTester tester,
    String query, {
    double width = 390,
    double height = 900,
    StintRepository? repository,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(
      Uri.parse('https://stint.example/?$query'),
    );
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      KeyedSubtree(
        key: UniqueKey(),
        child: app(
          launch.sharing(settings),
          repository ?? StintRepository(clock: () => studyMorning),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return settings;
  }

  // What a screen reader is told, in reading order.
  List<SemanticsData> heard(WidgetTester tester) {
    final all = <SemanticsData>[];
    void visit(SemanticsNode node) {
      if (!node.isMergedIntoParent) all.add(node.getSemanticsData());
      for (final child in node.debugListChildrenInOrder(
        DebugSemanticsDumpOrder.traversalOrder,
      )) {
        visit(child);
      }
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    return all;
  }

  String words(WidgetTester tester) => [
    for (final data in heard(tester))
      '${data.label} ${data.value} ${data.hint}'.trim(),
  ].where((s) => s.isNotEmpty).join('\n');

  FinderBase<SemanticsNode> control(
    Pattern label, [
    SemanticsAction action = SemanticsAction.tap,
  ]) => find.semantics.byPredicate((node) {
    if (node.isMergedIntoParent) return false;
    final data = node.getSemanticsData();
    // An icon key may be named by its tooltip alone, as Material's is.
    final said = (data.label.isEmpty ? data.tooltip : data.label).trim();
    return data.hasAction(action) &&
        (label is String ? said == label : said.contains(label));
  }, describeMatch: (_) => 'control "$label"');

  Future<void> tap(WidgetTester tester, Pattern label) async {
    final found = control(label);
    expect(found, findsAtLeast(1));
    tester.semantics.tap(found.last);
    await tester.pumpAndSettle();
  }

  void fits(WidgetTester tester, String page) {
    final fault = tester.takeException();
    if (fault != null) {
      fail('$page: ${fault is FlutterError ? fault.toStringDeep() : fault}');
    }
  }

  RegExp starting(String label) => RegExp('^${RegExp.escape(label)}');

  for (final width in [390.0, 820.0, 1440.0]) {
    for (final (name, options) in [
      ('day', ''),
      ('Arabic night at 200%', '&lang=ar&theme=night&scale=2'),
      ('German at 150%', '&lang=de&scale=1.5'),
      ('Japanese, compact', '&lang=ja&density=compact'),
    ]) {
      testWidgets('the parts fit ${width.round()}, $name', (tester) async {
        for (final page in ['today', 'time', 'comments', 'settings']) {
          await open(tester, 'page=$page$options', width: width);
          fits(tester, page);
        }
        final own = StintWords(
          StintLaunch.fromUri(Uri.parse('?x$options')).language,
        );
        for (final (page, label) in [
          ('time', own.addEntry),
          ('tasks', own.filters),
          ('tasks', own.select),
          if (has(Without.tour)) ('today', own.takeTour),
        ]) {
          await open(tester, 'page=$page$options', width: width);
          await tap(tester, starting(label));
          fits(tester, label);
          if (label == own.takeTour) {
            expect(words(tester), contains(own.tour.first.$1));
          }
        }
      });
      if (has(Without.report)) {
        testWidgets('the report fits ${width.round()}, $name', (tester) async {
          await open(tester, 'page=report$options', width: width);
          fits(tester, 'report');
        });
      }
    }
  }

  for (final language in ['ar', 'ja']) {
    testWidgets('nothing is said in English in $language', (tester) async {
      final own = StintWords(
        StintLaunch.fromUri(Uri.parse('?lang=$language')).language,
      );
      // Names that stay as they are: the app's, a task's number, a language's
      // own and a key's.
      final names = RegExp(
        r'\b(Stint|ST-\d+|ID|English|Deutsch|Control|Command|Ctrl|Cmd|Alt)\b',
        caseSensitive: false,
      );
      // This test listens. The test font draws Arabic an em wide, so rows that
      // fit in an edition's own fonts overflow here; the tests above measure.
      final report = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!'${details.exception}'.contains('overflowed')) {
          report?.call(details);
        }
      };
      final english = <String>{};
      void hear() => english.addAll(
        RegExp('.*[A-Za-z]{2,}.*')
            .allMatches(words(tester).replaceAll(names, ''))
            .map((line) => line[0]!),
      );
      for (final width in [390.0, 1440.0]) {
        for (final page in [
          'today',
          'tasks',
          'detail',
          'comments',
          'time',
          if (has(Without.report)) 'report',
          'settings',
        ]) {
          await open(tester, 'page=$page&lang=$language', width: width);
          hear();
        }
        for (final (page, label) in [
          ('time', own.addEntry),
          ('tasks', own.filters),
          ('tasks', own.select),
          if (has(Without.tour)) ('today', own.takeTour),
        ]) {
          await open(tester, 'page=$page&lang=$language', width: width);
          await tap(tester, starting(label));
          hear();
        }
      }
      if (has(Without.tour)) {
        // The command palette.
        await open(tester, 'page=settings&lang=$language', width: 1440);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        expect(words(tester), contains(own.takeTour));
        hear();
      }
      FlutterError.onError = report;
      expect(english, isEmpty);
    });
  }

  testWidgets('the timesheet and the report hold with no work logged', (
    tester,
  ) async {
    for (final width in [390.0, 1440.0]) {
      for (final page in ['time', if (has(Without.report)) 'report']) {
        await open(
          tester,
          'page=$page',
          width: width,
          repository: StintRepository(clock: () => studyMorning, empty: true),
        );
        fits(tester, page);
      }
      if (has(Without.report)) {
        expect(words(tester), contains(w.noMeasuredTasks));
        expect(words(tester), isNot(contains(w.withinEstimate)));
      }
    }
  });

  if (has(Without.dayFolds)) {
    const latest = 'Check the evening lighting',
        earlier = 'Proof the studio map',
        thursday = 'Pack the welcome table';

    testWidgets('a phone unfolds the latest day, a wide window every day', (
      tester,
    ) async {
      // Tall enough that a list built as it scrolls holds every day.
      await open(tester, 'page=time', height: 2400);
      expect(words(tester), contains(latest));
      expect(words(tester), isNot(contains(earlier)));
      await tap(tester, starting(w.dayHeading(DateTime(2026, 11, 16))));
      expect(words(tester), contains(earlier));
      expect(words(tester), contains(latest));
      await open(tester, 'page=time', width: 1440);
      expect(words(tester), allOf(contains(latest), contains(earlier)));
    });

    if (has(Without.dayArrows)) {
      testWidgets('arrow keys walk the days and Enter folds one', (
        tester,
      ) async {
        await open(tester, 'page=time', width: 1440, height: 2400);
        for (
          var i = 0;
          i < 60 &&
              primaryFocus?.context
                      ?.findAncestorWidgetOfExactType<RawDisclosure>() ==
                  null;
          i++
        ) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(words(tester), isNot(contains(thursday)));
        expect(words(tester), contains(latest));
      });
    }
  }

  testWidgets('the week reads against the target set in Settings', (
    tester,
  ) async {
    final settings = await open(tester, 'page=settings');
    final target = control(starting(w.weekTarget), SemanticsAction.decrease);
    expect(target, findsOne);
    tester.semantics.decrease(target);
    await tester.pumpAndSettle();
    expect(settings.weekTarget, lessThan(20 * 60));
    settings.update(() => settings.weekTarget = 15 * 60);
    await tester.pumpAndSettle();
    await tap(tester, RegExp('^${w.time}\\b'));
    expect(words(tester), contains('45m over your target'));
    if (has(Without.gauge)) {
      expect(words(tester), contains('15h 45m of 15h'));
      final gauge = tester.widget<RawGauge>(find.byType(RawGauge));
      expect(gauge.value, gauge.max, reason: 'a week past its target is full');
    }
  });

  if (has(Without.segmentedStart)) {
    testWidgets('an entry starts at one day and time, and its day unfolds', (
      tester,
    ) async {
      final repository = StintRepository(clock: () => studyMorning);
      await open(tester, 'page=time', repository: repository);
      await tap(tester, w.addEntry);
      void start(DateTime? at) => tester
          .widget<RawDateTimeField>(find.byType(RawDateTimeField))
          .onChanged!(at);
      start(null);
      await tester.pumpAndSettle();
      await tap(tester, w.addEntry);
      expect(words(tester), contains(w.startError));
      expect(repository.snapshot.entries.length, 20);
      start(DateTime(2026, 11, 17, 16));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'Sort the plates');
      await tester.pumpAndSettle();
      await tap(tester, w.addEntry);
      final entry = repository.snapshot.entries.last;
      expect(entry.date, DateTime(2026, 11, 17));
      expect((entry.start, entry.end), (16 * 60, 17 * 60));
      expect(words(tester), contains('Sort the plates'));
    });
  }

  testWidgets('filters take several projects and people', (tester) async {
    final repository = StintRepository(clock: () => studyMorning);
    await open(tester, 'page=tasks', repository: repository);
    await tap(tester, starting(w.filters));
    for (final name in ['Open studio', 'Field guide', 'Maya Reed']) {
      await tap(tester, name);
    }
    await tap(tester, w.apply);
    final open_ = repository.snapshot.tasks.where((t) => !t.done);
    final kept = open_.where(
      (t) => {'studio', 'guide'}.contains(t.project) && t.assignee == 'maya',
    );
    expect(kept.map((t) => t.project).toSet().length, 2);
    expect(words(tester), contains(w.text(kept.first.title)));
    final dropped = open_.firstWhere((t) => t.assignee != 'maya');
    expect(words(tester), isNot(contains(w.text(dropped.title))));
  });

  if (has(Without.toolbar)) {
    testWidgets('the commands on picked tasks are off until one is picked, and '
        'fold when a phone has no room', (tester) async {
      final repository = StintRepository(clock: () => studyMorning);
      await open(tester, 'page=tasks', repository: repository);
      await tap(tester, w.select);
      expect(control(w.complete), findsNothing);
      await tap(tester, starting('Proof the studio map'));
      expect(words(tester), contains(w.selected(1)));
      expect(control(w.complete), findsOne);
      if (control(w.delete).evaluate().isEmpty) await tap(tester, w.more);
      await tap(tester, w.delete);
      expect(repository.snapshot.tasks.length, 39);
    });
  }

  testWidgets('a comment is sent and joins the thread', (tester) async {
    final repository = StintRepository(clock: () => studyMorning);
    await open(tester, 'page=detail', repository: repository);
    await tap(tester, starting(w.comments));
    expect(words(tester), contains('It’s marked in blue on the studio copy.'));
    // With nothing written yet, Send says it is off.
    final send = heard(tester).lastWhere(
      (data) => starting(w.send)
          .hasMatch((data.label.isEmpty ? data.tooltip : data.label).trim()),
    );
    expect(send.flagsCollection.isEnabled, Tristate.isFalse);
    await tester.enterText(find.byType(EditableText).last, 'On the map now.');
    await tester.pumpAndSettle();
    await tap(tester, starting(w.send));
    expect(repository.snapshot.comments.last.text.$1, 'On the map now.');
    expect(words(tester), contains('On the map now.'));
    await tap(tester, starting(w.details));
    expect(words(tester), contains(w.estimate));
  });

  testWidgets('the field for a comment is as wide as a line of it', (
    tester,
  ) async {
    for (final width in [390.0, 820.0, 1440.0]) {
      await open(tester, 'page=comments', width: width);
      expect(
        tester.getSize(find.byType(EditableText).last).width,
        greaterThan(220),
        reason: '$width',
      );
    }
  });

  testWidgets('a task with no comments says so', (tester) async {
    // Tall enough that a list built as it scrolls holds the task.
    await open(tester, 'page=tasks', height: 2400);
    await tap(tester, RegExp('Confirm the print workshop'));
    await tap(tester, starting(w.comments));
    expect(words(tester), contains(w.noComments));
  });

  if (has(Without.tour)) {
    testWidgets('the tour starts from a key on Today or the command palette, '
        'and Escape ends it', (tester) async {
      await open(tester, 'page=today');
      await tap(tester, w.takeTour);
      expect(words(tester), contains(w.tour.first.$1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(words(tester), isNot(contains(w.tour.first.$1)));

      await open(tester, 'page=settings', width: 1440);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      await tap(tester, starting(w.takeTour));
      for (final (i, (title, _)) in w.tour.indexed) {
        expect(words(tester), contains(title));
        if (i < w.tour.length - 1) await tap(tester, 'Next');
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(words(tester), isNot(contains(w.tour.last.$1)));
      expect(words(tester), contains(w.greeting));
    });
  }

  if (has(Without.todayParts)) {
    // What the workspace holds now, read as an app's controller reads it.
    T read<T>(StintRepository repository, T Function(StintController) of) {
      final fixture = StintController(repository)..data = repository.snapshot;
      try {
        return of(fixture);
      } finally {
        fixture.dispose();
      }
    }

    for (final width in [390.0, 1440.0]) {
      testWidgets('a bar reads the running time against the estimate, and '
          'goes with the clock, at ${width.round()}', (tester) async {
        final repository = StintRepository(clock: () => studyMorning);
        await open(tester, 'page=today', width: width, repository: repository);
        final spent = read(repository, (c) => c.estimateAt(studyMorning))!;
        expect(words(tester), contains(w.againstEstimate));
        expect(
          words(tester),
          contains(w.spentOfEstimate(spent.spent, spent.estimate)),
        );
        fits(tester, 'the timer');

        await tap(tester, w.stopTimer);
        expect(repository.snapshot.timer, isNull);
        expect(words(tester), isNot(contains(w.againstEstimate)));
      });

      testWidgets('a drag puts the plan in order, and the activity reads '
          'down a timeline, at ${width.round()}', (tester) async {
        final repository = StintRepository(clock: () => studyMorning);
        await open(tester, 'page=today', width: width, repository: repository);
        final plan = read(repository, (c) => c.todayTasks);
        Finder lead(Task task) =>
            find.byKey(ValueKey('today-plan-lead-${task.id}'));
        // The first row mid-screen, so the drag stays clear of the edges,
        // where it would scroll the page under the row.
        Scrollable.ensureVisible(
          tester.element(lead(plan.first)),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        // Every edition's rows move by their grip, some by a long press
        // anywhere on the row too: the plan's first grip is its first row's,
        // ui_core's drag listener or a kit's own drag named for it.
        final listener = find.descendant(
          of: find.byKey(const ValueKey('today-plan')),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ReorderableDragStartListener &&
                widget is! ReorderableDelayedDragStartListener,
          ),
        );
        final grip = listener.evaluate().isNotEmpty
            ? listener
            : find.descendant(
                of: find.byKey(const ValueKey('today-plan')),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Semantics &&
                      widget.properties.label == w.dragToMove,
                ),
              );
        final from = tester.getCenter(grip.first);
        // ui_core's list moves the row once its end passes the middle of the
        // row under it: the row travels from the second row's mark to the
        // third's, short of the next one's middle whatever the rows'
        // heights. A kit's own drag follows the pointer: it travels just
        // past the second row's middle.
        double mark(Task task) => tester.getCenter(lead(task)).dy;
        final step = listener.evaluate().isNotEmpty
            ? mark(plan[2]) - mark(plan[1])
            : mark(plan[1]) - mark(plan.first) + 4;
        // Held, then moved, the row lands one row down.
        final drag = await tester.startGesture(from);
        await tester.pump(const Duration(milliseconds: 600));
        for (var i = 0; i < 6; i++) {
          await drag.moveBy(Offset(0, step / 6));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await drag.up();
        await tester.pumpAndSettle();
        expect(
          read(repository, (c) => c.todayTasks.map((t) => t.id).toList()),
          [plan[1].id, plan.first.id, ...plan.skip(2).map((t) => t.id)],
        );
        expect(
          plan.first.done,
          repository.snapshot.tasks
              .firstWhere((t) => t.id == plan.first.id)
              .done,
          reason: 'a drag is not a press',
        );

        expect(find.byKey(const ValueKey('today-feed')), findsOneWidget);
        final event = repository.snapshot.activity.first;
        await tester.ensureVisible(find.byKey(const ValueKey('today-feed')));
        await tester.pumpAndSettle();
        expect(
          words(tester),
          contains(
            w.eventAction(
              event,
              read(repository, (c) => c.personName(event.person)),
            ),
          ),
        );
        fits(tester, 'the plan');
      });
    }
  }

  if (has(Without.report)) {
    testWidgets('a screen reader hears the report in hours and minutes', (
      tester,
    ) async {
      await open(tester, 'page=report', width: 1440);
      final said = words(tester);
      expect(said, matches(RegExp('Week total.*15h 45m')));
      expect(said, contains('1h 15m'));
      expect(said, matches(RegExp('Average day.*3h 9m')));
      expect(said, contains('Mon 2h 30m, Tue 3h'));
      expect(said, contains('Within estimate: 6 of 10 finished tasks'));
      expect(find.byType(RawHeatmap), findsOneWidget);
    });
  }
}
