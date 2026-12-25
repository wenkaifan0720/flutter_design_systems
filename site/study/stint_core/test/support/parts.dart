import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'dates.dart';
import 'rows.dart';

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

  /// A tree of the projects under their clients on a wide window: the
  /// edition lists them under each client there too.
  tree,

  /// A card of a teammate's facts as a pointer rests on their avatar: a
  /// tooltip names them, and the Team tab has the rest.
  hoverCard,

  /// A chart of a project's hours week by week against its budget: the
  /// edition gives the hours used against the budget alone.
  chart,

  /// The way up from a task to its project on a wide window: the edition's
  /// bar has Back alone, as an iPad's.
  breadcrumb,

  /// A menu key on a task's row: a swipe and a long press hold a task's
  /// commands.
  rowMenu,
}

/// Walks what an edition does with its look's parts: the week's target, the
/// entries by day, an entry's start, filters of several choices, the commands
/// on picked tasks, comments, the report and the tour. It finds everything by
/// what a screen reader hears, so it reads the same for every look.
///
/// [detailReplacesList] is for an edition that opens a task in the list's
/// place on a wide window, as an iPad pushes it: no other task shows beside
/// it there.
///
/// [loadFonts] loads the edition's own faces before a page is measured. The
/// test font draws every letter an em wide: a figure and its Chinese unit that
/// fit a phone's tile in the edition's face overflow it in the test font.
void checkParts({
  required Widget Function(StintLaunch launch, StintRepository repository) app,
  Set<Without> without = const {},
  bool detailReplacesList = false,
  Future<void> Function()? loadFonts,
}) {
  const w = StintWords();
  bool has(Without part) => !without.contains(part);
  checkDateOrder(app: app);
  checkRows(app: app, menus: has(Without.rowMenu));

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
    if (loadFonts != null) await tester.runAsync(loadFonts);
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

  /// Opens the field named [label] by its own tap, or by a press where it
  /// stands when the name sits on a group round it or on a read-only field
  /// with no tap of its own.
  Future<void> openField(WidgetTester tester, String label) async {
    if (control(starting(label)).evaluate().isNotEmpty) {
      await tap(tester, starting(label));
    } else {
      final field = find.descendant(
        of: find.bySemanticsLabel(starting(label)),
        matching: find.byType(EditableText),
      );
      if (field.evaluate().isNotEmpty) {
        await tester.tap(field.last);
      } else {
        // The name heard on its own, then the field it names.
        final order = <SemanticsNode>[];
        void visit(SemanticsNode node) {
          if (!node.isMergedIntoParent) order.add(node);
          node
              .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
              .forEach(visit);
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
        final at = order.lastIndexWhere(
          (n) => n.getSemanticsData().label.startsWith(label),
        );
        final next = order
            .skip(at)
            .firstWhere(
              (n) => n.getSemanticsData().hasAction(SemanticsAction.tap),
            );
        tester.semantics.tap(find.semantics.byPredicate((n) => n == next));
      }
      await tester.pumpAndSettle();
    }
  }

  // A pager's key to the second page, by number or as the next.
  final pageTwo = RegExp(
    r'^(go to )?(page )?2$|^next( page)?$',
    caseSensitive: false,
  );

  /// Picks [options] in the field of several choices named [field] (or, with
  /// no such field, in its group of checks), then leaves its list.
  Future<void> choose(
    WidgetTester tester,
    String field,
    List<String> options,
  ) async {
    for (final option in options) {
      if (control(option).evaluate().isEmpty) await openField(tester, field);
      await tap(tester, option);
    }
    if (control(w.apply).evaluate().isEmpty) {
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
  }

  for (final width in [390.0, 820.0, 1440.0]) {
    for (final (name, options) in [
      ('day', ''),
      ('Arabic night at 200%', '&lang=ar&theme=night&scale=2'),
      ('Spanish at 150%', '&lang=es&scale=1.5'),
      ('Chinese, compact', '&lang=zh&density=compact'),
    ]) {
      testWidgets('the parts fit ${width.round()}, $name', (tester) async {
        for (final page in [
          'today',
          'time',
          'detail',
          'comments',
          'settings',
          'tasks&layout=table&status=done',
          'projects',
          'project',
          'team',
        ]) {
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
          ('tasks', own.newTask),
          // The viewer, on a picture.
          ('detail', own.text(seedAttachments()[1].name)),
          if (has(Without.tour)) ('today', own.takeTour),
        ]) {
          await open(tester, 'page=$page$options', width: width);
          // A key the bar has no room for is in its More menu, as iPadOS
          // folds a bar's keys.
          if (control(starting(label)).evaluate().isEmpty &&
              control(own.more).evaluate().isNotEmpty) {
            await tap(tester, own.more);
          }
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

  for (final language in ['ar', 'zh']) {
    testWidgets('nothing is said in English in $language', (tester) async {
      final own = StintWords(
        StintLaunch.fromUri(Uri.parse('?lang=$language')).language,
      );
      // Names that stay as they are: the app's, a task's number, a language's
      // own and a key's.
      final names = RegExp(
        r'\b(Stint|ST-\d+|ID|English|Español|Control|Command|Ctrl|Cmd|Alt|'
        r'PDF|HEIC|KB|MB)\b|\.(png|jpe?g|heic|pdf)\b|_v\d',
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
          'tasks&layout=table&status=done',
          'detail',
          'comments',
          'time',
          if (has(Without.report)) 'report',
          'settings',
          'projects',
          'project',
          'team',
        ]) {
          await open(tester, 'page=$page&lang=$language', width: width);
          hear();
        }
        for (final (page, label) in [
          ('time', own.addEntry),
          ('tasks', own.filters),
          ('tasks', own.select),
          ('tasks', own.newTask),
          ('detail', own.text(seedAttachments()[1].name)),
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

  testWidgets('filters take several projects, people and labels', (
    tester,
  ) async {
    final repository = StintRepository(clock: () => studyMorning);
    await open(tester, 'page=tasks', repository: repository);
    await tap(tester, starting(w.filters));
    for (final name in ['Open studio', 'Field guide']) {
      await tap(tester, name);
    }
    await choose(tester, w.assignee, ['Maya Reed', 'Sam Okafor']);
    await choose(tester, w.labels, [w.labelName(Label.review)]);
    await tap(tester, w.apply);
    bool kept(Task t) =>
        {'studio', 'guide'}.contains(t.project) &&
        {'maya', 'sam'}.contains(t.assignee) &&
        t.labels.contains(Label.review);
    final open_ = repository.snapshot.tasks.where((t) => !t.done);
    expect(open_.where(kept), isNotEmpty);
    final heard = words(tester);
    for (final t in open_) {
      expect(heard.contains(w.text(t.title)), kept(t), reason: t.id);
    }
  });

  testWidgets('a wide window opens Filters under their key, and they change '
      'the list as they go', (tester) async {
    await open(tester, 'page=tasks', width: 1440);
    const workshop = 'Confirm the print workshop';
    expect(words(tester), contains(workshop));
    await tap(tester, starting(w.filters));
    expect(control(w.apply), findsNothing);
    // An order picked there keeps them open: a select's list that stood as
    // a page of its own would close them.
    final byTitle = w.sortName(TaskSort.title);
    if (control(byTitle).evaluate().isEmpty) await openField(tester, w.sort);
    // Picked by pointer, as a hand picks it: a list that floats outside the
    // popover must not close it.
    await tester.tap(find.bySemanticsLabel(byTitle).hitTestable().last);
    await tester.pumpAndSettle();
    expect(control(w.reset), findsOneWidget);
    // So does a person picked from the people field's list.
    if (control('Maya Reed').evaluate().isEmpty) {
      await openField(tester, w.assignee);
    }
    await tester.tap(find.bySemanticsLabel('Maya Reed').hitTestable().last);
    await tester.pumpAndSettle();
    expect(control(w.reset), findsOneWidget);
    await tap(tester, 'Open studio');
    // Escape leaves the popover; nothing was applied, and the list is changed.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(words(tester), isNot(contains(workshop)));
    // The studio's tasks for Maya, by title.
    expect(words(tester), contains('Proof the studio map'));
    expect(words(tester), isNot(contains('Check the evening lighting')));
  });

  testWidgets('a wide window shows tasks as a table: a heading sorts, done '
      'tasks come a page at a time, and a row opens its task', (tester) async {
    await open(
      tester,
      'page=tasks&layout=table&status=done',
      width: 1440,
      height: 6000,
    );
    final done = {
      for (final t in seedTasks())
        if (t.done) w.text(t.title),
    };
    List<String> rows() => [
      for (final line in words(tester).split('\n'))
        ...done.where(line.contains).take(1),
    ];
    expect(rows().length, TaskTable.donePageSize);
    await tap(tester, w.title);
    expect(rows().first, 'Answer workshop sign-ups');
    // A long page's pager stands at its foot, where a reader scrolls to.
    for (final e in find.byType(Scrollable).evaluate()) {
      final position = (e as StatefulElement).state as ScrollableState;
      position.position.jumpTo(position.position.maxScrollExtent);
    }
    await tester.pumpAndSettle();
    await tap(tester, pageTwo);
    expect(rows().length, 70 - TaskTable.donePageSize);
    await open(tester, 'page=tasks&layout=table', width: 1440);
    await tap(tester, starting('Proof the studio map'));
    expect(words(tester), contains(w.taskDetail));
  });

  testWidgets('a new task opens empty, and joins the list once saved', (
    tester,
  ) async {
    final repository = StintRepository(clock: () => studyMorning);
    await open(tester, 'page=tasks', width: 1440, repository: repository);
    await tap(tester, w.newTask);
    expect(words(tester), contains(w.newTask));
    await tap(tester, starting(w.title));
    tester.testTextInput.enterText('Hang the guide proofs');
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    final added = repository.snapshot.tasks.last;
    expect((added.id, added.title.$1), ('ST-141', 'Hang the guide proofs'));
    expect(words(tester), contains('Hang the guide proofs'));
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
      expect(repository.snapshot.tasks.length, 99);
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

  testWidgets('a file is added, uploads, opens in the viewer, and comes back '
      'after Remove', (tester) async {
    final repository = StintRepository(
      clock: () => studyMorning,
      chooseFiles: () async => [
        (name: 'canal-path.heic', size: 200000, data: null),
      ],
    );
    for (final width in [390.0, 1440.0]) {
      await open(tester, 'page=detail', width: width, repository: repository);
      final before = repository.snapshot.attachments.length;
      // The key in the place to drop files, whatever word its kit gives it
      // ("Add files", "Choose files"). Settling would wait out the upload.
      final zone = find.byType(FileDropTarget).last;
      await tester.ensureVisible(zone);
      await tester.pumpAndSettle();
      SemanticsNode? key;
      for (final part
          in find
              .descendant(
                of: zone,
                matching: find.byWidgetPredicate((_) => true),
              )
              .evaluate()) {
        final node = part.renderObject?.debugSemantics;
        if (node != null &&
            !node.isMergedIntoParent &&
            node.getSemanticsData().hasAction(SemanticsAction.tap)) {
          key = node;
          break;
        }
      }
      expect(key, isNotNull, reason: 'a key to choose files');
      tester.semantics.tap(find.semantics.byPredicate((n) => n == key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(repository.snapshot.attachments.length, before + 1);
      // The row on its way has a key to stop it.
      expect(control(RegExp(RegExp.escape(w.cancelUpload))), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(repository.snapshot.attachments.last.uploading, isFalse);
      expect(words(tester), isNot(contains(w.cancelUpload)));
      await tap(tester, starting('canal-path.heic'));
      expect(words(tester), contains(w.noPreview));
      await tap(tester, starting(w.removeFile));
      expect(repository.snapshot.attachments.length, before);
      expect(words(tester), contains(w.fileRemoved('canal-path.heic')));
      await tap(tester, w.undo);
      expect(repository.snapshot.attachments.length, before + 1);
      // The next round starts from the files as they were.
      repository.detach(repository.snapshot.attachments.last.id);
    }
  });

  testWidgets('the Comments tab counts what is unread until it opens', (
    tester,
  ) async {
    final repository = StintRepository(clock: () => studyMorning);
    await open(tester, 'page=detail', repository: repository);
    expect(words(tester), contains(w.unreadCount(2)));
    await tap(tester, starting(w.comments));
    await tap(tester, starting(w.details));
    expect(words(tester), isNot(contains(w.unreadCount(2))));
  });

  if (has(Without.breadcrumb)) {
    testWidgets('on a wide window, a breadcrumb goes up to the task’s '
        'project, and its first step to Projects', (tester) async {
      await open(tester, 'page=detail', width: 1440);
      // The list beside the task, where the edition keeps it there.
      if (!detailReplacesList) {
        expect(words(tester), contains('Edit the walking route'));
      }
      await tap(tester, 'Open studio');
      expect(words(tester), contains(w.usedOfBudget(86 * 60, 80 * 60)));
      expect(words(tester), isNot(contains('Edit the walking route')));
      await open(tester, 'page=detail', width: 1440);
      await tap(tester, w.projects);
      expect(words(tester), contains(w.chooseProject));
    });
  }

  for (final width in [390.0, 1440.0]) {
    testWidgets('Projects lists the projects by client, and one opens its '
        'page, at ${width.round()}', (tester) async {
      await open(tester, 'page=projects', width: width);
      final said = words(tester);
      for (final name in [
        'Northgate Arts Centre',
        'Riverside Nature Trust',
        'Field guide',
        'Trail signs',
        'Summer print fair',
      ]) {
        expect(said, contains(name));
      }
      await tap(tester, starting('Field guide'));
      final page = words(tester);
      expect(page, contains(w.usedOfBudget(118 * 60, 160 * 60)));
      if (has(Without.chart)) expect(page, contains(w.hoursToDate));
      expect(page, contains(w.budget));
      expect(page, contains(w.dates));
      expect(page, contains(w.openTaskCount(10)));
      fits(tester, 'a project');
    });
  }

  EditableText budgetField(WidgetTester tester) => tester.widget<EditableText>(
    find.byWidgetPredicate(
      (widget) => widget is EditableText && widget.controller is BudgetText,
    ),
  );

  testWidgets('a budget typed in whole hours reads at once against the hours '
      'used, and a project moves on through its stages', (tester) async {
    final repository = StintRepository(clock: () => studyMorning);
    await open(tester, 'page=project', width: 1440, repository: repository);
    expect(budgetField(tester).controller.text, '160');
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) => widget is EditableText && widget.controller is BudgetText,
      ),
      '200',
    );
    await tester.pumpAndSettle();
    expect(repository.snapshot.plans['guide']!.budget, 200 * 60);
    expect(words(tester), contains(w.usedOfBudget(118 * 60, 200 * 60)));
    await tap(tester, w.moveTo(ProjectStage.review));
    expect(repository.snapshot.plans['guide']!.stage, ProjectStage.review);
    expect(control(w.moveTo(ProjectStage.delivered)), findsOne);
    // The open studio has run past its budget, and says so.
    await open(tester, 'page=projects', width: 1440);
    await tap(tester, starting('Open studio'));
    expect(words(tester), contains(w.usedOfBudget(86 * 60, 80 * 60)));
  });

  testWidgets("Show tasks shows the project's open tasks", (tester) async {
    await open(tester, 'page=project', height: 2400);
    await tap(tester, w.showTasks);
    expect(words(tester), contains('Edit the walking route'));
    expect(words(tester), isNot(contains('Proof the studio map')));
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets("the Team tab names each teammate's work, task and week, at "
        '${width.round()}', (tester) async {
      await open(tester, 'page=projects', width: width, height: 2400);
      await tap(tester, starting(w.team));
      final said = words(tester);
      expect(said, contains('Cartography'));
      expect(said, contains(w.nowOn('Edit the walking route')));
      expect(said, contains(w.weekHours(25 * 60 + 30)));
      expect(said, contains(w.weekHours(15 * 60 + 45)));
      fits(tester, 'the team');
    });
  }

  if (has(Without.tree)) {
    testWidgets('a wide window shows the projects as a tree that folds by '
        'client', (tester) async {
      await open(tester, 'page=projects', width: 1440);
      expect(words(tester), contains('Trail signs'));
      await tap(tester, starting('Riverside Nature Trust'));
      expect(words(tester), isNot(contains('Trail signs')));
      await tap(tester, starting('Riverside Nature Trust'));
      expect(words(tester), contains('Trail signs'));
    });
  }

  if (has(Without.hoverCard)) {
    testWidgets("a pointer resting on a teammate's avatar shows their work, "
        'task and week', (tester) async {
      await open(tester, 'page=project', width: 1440);
      expect(
        find.textContaining('Cartography', findRichText: true),
        findsNothing,
      );
      // The team may stand below the fold, as on a long page.
      final sam = find.byKey(const ValueKey('person-sam')).first;
      await tester.ensureVisible(sam);
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await tester.pump();
      await mouse.moveTo(tester.getCenter(sam));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      // On the screen: a card that comes with a pointer is no stop for a
      // screen reader, which hears the same on the Team tab.
      for (final fact in [
        'Cartography',
        w.nowOn('Edit the walking route'),
        w.weekHours(25 * 60 + 30),
      ]) {
        expect(find.textContaining(fact, findRichText: true), findsOne);
      }
    });
  }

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
