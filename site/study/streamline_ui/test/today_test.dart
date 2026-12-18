import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart'
    show StreamlineBarChart, streamlineLoadFonts;
import 'package:stint_core/stint_core.dart';
import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/today_alignment.dart';

import 'support.dart';

void main() {
  checkTodayAlignment(
    hero: TodayHero.columns,
    hasTimerLamp: false,
    // The week is StreamlineBarChart: its names under its bars are checked
    // in the package (instruments_test.dart, 'bar chart names').
    weekChart: true,
    loadFonts: streamlineLoadFonts,
    app: (launch, repository) =>
        StintStreamline(launch: launch, repository: repository),
  );
  const w = StintWords();
  testWidgets('the live timer, picker and plan update one workspace', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var now = studyMorning;
    final repo = StintRepository(clock: () => now);
    await tester.pumpWidget(StintStreamline(repository: repo));
    await tester.pumpAndSettle();
    expect(say('01:42:00'), findsOneWidget);
    now = now.add(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(say('01:42:02'), findsOneWidget);

    Future<void> press(String text) async {
      final label = say(text).first;
      await tester.ensureVisible(label);
      await tester.tap(label);
      await tester.pumpAndSettle();
    }

    Future<void> choose(String title) async {
      final field = find.byType(EditableText).last;
      await tester.tap(field);
      await tester.enterText(field, title);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }

    await press(w.switchTask);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(repo.snapshot.timer?.taskId, 'ST-101');
    await press(w.switchTask);
    await choose('Edit the walking route');
    expect(repo.snapshot.timer?.taskId, 'ST-102');
    expect(repo.snapshot.entries.length, 21);
    await press(w.stopTimer);
    expect(repo.snapshot.timer, isNull);
    expect(repo.snapshot.entries.length, 22);
    final savedEntry = repo.snapshot.activity.first;
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('today-timer-card')),
        matching: say(w.eventAction(savedEntry, w.text(team.first.name))),
      ),
      findsOneWidget,
    );
    await press(w.startTimer);
    await choose('Proof the studio map');
    expect(repo.snapshot.timer?.taskId, 'ST-101');

    final row = find.byKey(const ValueKey('plan-ST-102'));
    await tester.ensureVisible(row);
    await tester.tap(
      find.descendant(of: row, matching: say('Edit the walking route')),
    );
    await tester.pumpAndSettle();
    expect(
      repo.snapshot.tasks.singleWhere((t) => t.id == 'ST-102').done,
      isTrue,
    );
    expect(
      tester.getSemantics(row),
      isSemantics(hasCheckedState: true, isChecked: true, hasTapAction: true),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the readings open the places their figures come from', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      StintStreamline(repository: StintRepository(clock: () => studyMorning)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('today-stat-hours')));
    await tester.pumpAndSettle();
    expect(say(w.weekTarget), findsOneWidget);
    await tester.tap(say(w.today).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('today-stat-tasks')));
    await tester.pumpAndSettle();
    expect(say(w.totalTasks(30)), findsOneWidget);
  });

  testWidgets('Tab walks the plan in task order on a phone', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repo = StintRepository(clock: () => studyMorning);
    final model = StintController(repo)..data = repo.snapshot;
    addTearDown(model.dispose);
    await tester.pumpWidget(StintStreamline(repository: repo));
    await tester.pumpAndSettle();
    final rows = [
      for (final task in model.todayTasks)
        find.byKey(ValueKey('plan-${task.id}')),
    ];
    for (var step = 0; step < 24; step++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      if (isSemantics(isFocused: true)
          .matches(tester.getSemantics(rows.first), {})) {
        break;
      }
    }
    for (final (index, row) in rows.indexed) {
      // Each row's grip, its second stop, comes before the next row.
      for (
        var stop = 0;
        index > 0 &&
            stop < 2 &&
            !isSemantics(isFocused: true).matches(tester.getSemantics(row), {});
        stop++
      ) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(tester.getSemantics(row), isSemantics(isFocused: true));
      final centre = tester.getCenter(row);
      expect(centre.dy, inInclusiveRange(56, 760));
    }
  });

  testWidgets('paired plan and team windows line up after Arabic text wraps', (
    tester,
  ) async {
    await tester.runAsync(streamlineLoadFonts);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(768, 3000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const words = StintWords(StintLanguage.ar);
    for (final switched in [false, true]) {
      final repository = StintRepository(clock: () => studyMorning);
      if (switched) repository.track('ST-102');
      await tester.pumpWidget(
        StintStreamline(
          key: UniqueKey(),
          launch: const StintLaunch(language: StintLanguage.ar),
          repository: repository,
        ),
      );
      await tester.pumpAndSettle();
      Rect face(String key) =>
          tester.getRect(find.byKey(ValueKey('today-$key')));
      // The plan's frame holds its reorderable list and the row to every
      // task.
      final plan = face('plan-face'), team = face('team');
      expect(plan.left, greaterThan(team.right));
      expect(plan.top, closeTo(team.top, 1));
      expect(plan.bottom, closeTo(team.bottom, 1));
      final blockHeading = tester.getTopLeft(say(words.timeBlocks)).dy;
      final feedHeading = tester.getTopLeft(say(words.recentActivity)).dy;
      expect(blockHeading, closeTo(feedHeading, 1));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('paired plan rows take a tap where they paint at 1440', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      StintStreamline(repository: StintRepository(clock: () => studyMorning)),
    );
    await tester.pumpAndSettle();
    final rows = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('plan-'),
    );
    expect(rows, findsAtLeastNWidgets(4));
    for (var i = 0; i < rows.evaluate().length; i++) {
      final painted = tester.getRect(rows.at(i));
      final node = tester.getSemantics(rows.at(i));
      var rect = node.rect;
      for (var n = node; ; n = n.parent!) {
        if (n.transform != null) {
          rect = MatrixUtils.transformRect(n.transform!, rect);
        }
        if (n.parent == null) break;
      }
      // A screen reader's tap lands on the row the eye sees.
      expect(
        (rect.center.dy - painted.center.dy).abs(),
        lessThan(2),
        reason: 'plan row $i paints at $painted, its semantics at $rect',
      );
    }
    handle.dispose();
  });

  testWidgets('right to left, the clock keeps to the card\'s start', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      StintStreamline(
        launch: const StintLaunch(language: StintLanguage.ar),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
    final card = tester.getRect(find.byKey(const ValueKey('today-timer-card')));
    final digits = tester.getRect(
      find.byKey(const ValueKey('today-timer-digits')),
    );
    // The digits' own box, no wider than they are, at the card's start (the
    // right), not a full-width line painted from the left.
    expect(digits.width, lessThan(card.width / 2));
    expect(card.right - digits.right, lessThan(48));
  });

  // Today's week is the look's bar chart. At 390 in Arabic and at 200% text
  // it prints every day's name whole inside the chart, none thinned out or
  // cut, and a screen reader hears each day's hours.
  for (final (language, scale) in [
    (StintLanguage.ar, 1.0),
    (StintLanguage.en, 2.0),
    (StintLanguage.ar, 2.0),
  ]) {
    testWidgets(
      'Today at 390 in ${language.name} at ${(scale * 100).round()}%: '
      'every day named in the chart, and each heard',
      (tester) async {
        await tester.runAsync(streamlineLoadFonts);
        final semantics = tester.ensureSemantics();
        tester.view
          ..physicalSize = const Size(390, 2400)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final repo = StintRepository(clock: () => studyMorning);
        final fixture = StintController(repo)..data = repo.snapshot;
        addTearDown(fixture.dispose);
        await tester.pumpWidget(
          StintStreamline(
            launch: StintLaunch(language: language),
            repository: repo,
          ),
        );
        await tester.pumpAndSettle();
        final w = StintWords(language);
        final chart = find.byType(StreamlineBarChart);
        expect(chart, findsOneWidget);

        // What the chart paints: its names are its lowest row of words.
        final canvas = _Words();
        tester
            .renderObject<RenderBox>(chart)
            .paint(TestRecordingPaintingContext(canvas), Offset.zero);
        final lowest = canvas.words.map((p) => p.$1.dy).reduce(math.max);
        final names = [
          for (final (at, length) in canvas.words)
            if (at.dy == lowest) (at, length),
        ];
        final width = tester.getSize(chart).width;
        expect(names, hasLength(7), reason: 'a name for every day');
        for (final (at, length) in names) {
          expect(
            at.dx,
            greaterThanOrEqualTo(0),
            reason: 'not cut at its start',
          );
          expect(
            at.dx + length,
            lessThanOrEqualTo(width),
            reason: 'not cut at its end',
          );
        }

        // A screen reader hears each day and its hours.
        final heard = tester.getSemantics(find.bySemanticsLabel(w.logged));
        final week = mondayOf(studyToday);
        final daily = fixture.dailyMinutes(week);
        for (var i = 0; i < 7; i++) {
          final day = addDays(week, i);
          expect(
            heard.value,
            contains('${w.weekday(day)} ${w.duration(daily[i])}'),
          );
        }
        semantics.dispose();
      },
    );
  }
}

// A recording canvas that keeps each line of words' place and length as it
// is drawn: a chart lets its painters go once they have painted.
class _Words extends TestRecordingCanvas {
  final words = <(Offset, double)>[];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    words.add((offset, paragraph.longestLine));
    super.drawParagraph(paragraph, offset);
  }
}
