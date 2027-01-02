import 'dart:math' as math;
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart' show OpenedPage;

import 'columns.dart';
import 'entries.dart';
import 'field_edges.dart';
import 'landings.dart';
import 'menus.dart';
import 'rows.dart';
import 'screen.dart';
import 'shares.dart';
import 'sizes.dart';
import 'switches.dart';
import 'turns.dart';

/// Walks the pages by themselves: the timer and the plan, the timesheet and
/// the report, a task with its files and comments, the filters, a project's
/// facts, the team, Settings and the tour; and all of them with nothing in
/// them, or while they can't be read.
void checkPages({
  required Widget Function(StintLaunch launch, StintRepository repository) app,
  required Future<void> Function() loadFonts,
  String design = '',

  /// Whether a form's button sleeps until the form has what it can't do
  /// without ([StudioKit.until]).
  bool sleeps = false,

  /// Whether a chat stays open beside the page one goes to on a computer, as a
  /// window on a desk does.
  bool talkStays = false,

  /// The widths at which a talk's field stands further in than the talk, by
  /// how much, and why ([checkFieldEdges]).
  Map<int, (double by, String why)> fieldInset = const {},

  /// The same under a task; as [fieldInset] when null.
  Map<int, (double by, String why)>? taskFieldInset,

  /// The widths at which the talk ends at a scroll bar, over which its field
  /// runs, and how wide that is ([checkFieldEdges]).
  Map<int, double> talkBar = const {},

  /// Whether the look's keys are shaded without an edge, as clay is: they are
  /// measured by their place, not in the picture.
  bool soft = false,

  /// Whether the look stands on glass or film whose colours change along a row, so
  /// that a faint step there is no edge.
  bool film = false,

  /// How far a light round that field shines past its edges, and why
  /// ([checkFieldEdges]).
  (double by, String why) fieldGlow = const (0, ''),

  /// What a look sizes or places otherwise on purpose, and why ([checkSizes]).
  Map<String, String> sizesUnless = const {},

  /// The app as its sizes and edges are measured, where that is not [app]: a look
  /// whose ground has a grain draws it smooth, for edges are found in the picture.
  Widget Function(StintLaunch launch, StintRepository repository)? measured,

  /// The key that folds the side list of a window, and what a look's columns do
  /// otherwise on purpose, and why ([checkColumns]).
  Pattern? fold,
  Map<String, String> columnsUnless = const {},

  /// What moves over a switch on purpose in a look, and why ([checkSwitches]).
  Map<String, String> switchesUnless = const {},

  /// What a look shows between two pages on purpose, and why ([checkTurns]).
  Map<String, String> turnsUnless = const {},

  /// Why each option of a choice in the filters is a Tab stop, where a look has
  /// no radio buttons there.
  String? filterStopsUnless,

  /// A look's own table of sizes at a width ([checkSizes]).
  Map<String, (double size, Set<int> weights)> Function(double width)? roles,
}) {
  const w = StintWords();
  final studio = StudioTester(app, loadFonts: loadFonts);
  const phone = 402.0, desktop = 1440.0;
  checkRows(app: app, menus: false, loadFonts: loadFonts);
  final plain = measured == null
      ? studio
      : StudioTester(measured, loadFonts: loadFonts);
  checkFieldEdges(
    plain,
    soft: soft,
    inset: fieldInset,
    taskInset: taskFieldInset,
    glow: fieldGlow,
    bar: talkBar,
  );
  checkSizes(plain, soft: soft, film: film, unless: sizesUnless, roles: roles);
  checkColumns(studio, unless: columnsUnless, fold: fold);
  checkSwitches(studio, unless: switchesUnless);
  checkTurns(studio, unless: turnsUnless);
  checkEscape(studio);
  checkEntries(studio);
  checkLandings(studio);
  checkMenus(studio);

  // What the studio holds now, as the app reads it.
  T read<T>(StintRepository kept, T Function(StintController c) of) {
    final model = StintController(kept)..data = kept.snapshot;
    try {
      return of(model);
    } finally {
      model.dispose();
    }
  }

  Future<void> command(WidgetTester tester, LogicalKeyboardKey key) async {
    await shortcut(tester, key);
    await settle(tester);
  }

  Future<void> escape(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
  }

  for (final width in [phone, desktop]) {
    final at = 'at ${width.round()}';

    void walk(String name, WidgetTesterCallback body) {
      final tried = name.replaceAll(at, '');
      if (walksAt(design, tried, phone: width == phone)) {
        testWidgets(name, body);
      }
    }

    walk('a share of no tasks is not given, $at', (tester) async {
      await studio.open(
        tester,
        'page=report',
        width: width,
        repository: StintRepository(clock: () => studyMorning, empty: true),
      );
      expect(words(tester), isNot(contains(w.withinEstimate)));
    });

    walk('what can\'t be read is tried again, $at', (tester) async {
      await studio.open(
        tester,
        'page=tasks',
        width: width,
        repository: StintRepository(clock: () => studyMorning, failNext: true),
      );
      expect(words(tester), contains(w.loadError));
      // The kit's own word for it.
      await press(tester, RegExp('^(${w.retry}|${w.tryAgain})'));
      expect(words(tester), contains('Send the materials list'));
    });

    walk('the timer goes with the clock, turns to another task and '
        'stops, $at', (tester) async {
      var now = studyMorning;
      final kept = StintRepository(clock: () => now);
      await studio.open(
        tester,
        'page=today',
        width: width,
        height: 2400,
        repository: kept,
      );
      final entries = kept.snapshot.entries.length;
      expect(words(tester), contains(w.elapsedLabel('01:42:00')));
      final spent = read(kept, (c) => c.estimateAt(now))!;
      expect(
        words(tester),
        contains(w.spentOfEstimate(spent.spent, spent.estimate)),
      );
      now = now.add(const Duration(seconds: 2));
      await settle(tester, 1000);
      expect(words(tester), contains(w.elapsedLabel('01:42:02')));
      await press(tester, w.switchTask);
      final field = find.byType(EditableText).last;
      await tester.enterText(field, 'Edit the walking route');
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      expect(kept.snapshot.timer?.taskId, 'ST-102');
      expect(kept.snapshot.entries, hasLength(entries + 1));
      await press(tester, w.stopTimer);
      expect(kept.snapshot.timer, isNull);
      expect(kept.snapshot.entries, hasLength(entries + 2));
      await press(tester, w.startTimer);
      expect(kept.snapshot.timer, isNotNull);
    });

    walk('the plan is checked off, and put in order by a drag, $at', (
      tester,
    ) async {
      final kept = await studio.open(tester, 'page=today', width: width);
      List<Task> plan() => read(kept, (c) => c.todayTasks);
      final [first, second, third, ...] = plan();
      Rect row(Task task) =>
          tester.getRect(find.byKey(ValueKey('plan-${task.id}')));
      Scrollable.ensureVisible(
        tester.element(find.byKey(ValueKey('plan-${first.id}'))),
        alignment: .4,
      );
      await settle(tester);
      // By its grip, which stands at the row's end.
      final drag = await tester.startGesture(
        row(first).centerRight - const Offset(14, 0),
      );
      await tester.pump(kLongPressTimeout);
      // A little past the middle of the next.
      final step = row(third).center.dy - row(second).center.dy + 4;
      for (var i = 0; i < 8; i++) {
        await drag.moveBy(Offset(0, step / 8));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await drag.up();
      await settle(tester);
      expect(plan().take(3).map((t) => t.id), [second.id, first.id, third.id]);
      expect(plan()[1].done, first.done, reason: 'a drag is not a press');
      // Its row in the plan: who is at work on it may be named on the page too.
      final box = find.semantics.byPredicate((node) {
        if (node.isMergedIntoParent) return false;
        final data = node.getSemanticsData();
        return data.flagsCollection.isChecked != CheckedState.none &&
            data.label.startsWith(w.text(second.title));
      }, describeMatch: (_) => 'the plan\'s ${w.text(second.title)}');
      tester.semantics.tap(box);
      await settle(tester);
      expect(plan().first.done, isTrue);
      tester.semantics.tap(box);
      await settle(tester);
      expect(plan().first.done, isFalse);
    });

    walk('an entry is made, once it says what it was for, $at', (tester) async {
      final kept = await studio.open(tester, 'page=time', width: width);
      final before = kept.snapshot.entries.length;
      await begin(tester, w, w.addEntry, w.anEntry);
      if (sleeps) {
        expect(asleep(tester, w.addEntry), isTrue);
      } else {
        await press(tester, w.addEntry);
        expect(words(tester), contains(w.noteError));
      }
      expect(kept.snapshot.entries, hasLength(before));
      await write(tester, w.note, 'Sort the plates');
      await press(tester, w.addEntry);
      expect(kept.snapshot.entries, hasLength(before + 1));
      expect(kept.snapshot.entries.last.note.$1, 'Sort the plates');
      expect(words(tester), contains(w.entrySaved));
    });

    walk('the week reads against its target from Settings, $at', (
      tester,
    ) async {
      await studio.open(tester, 'page=settings', width: width, height: 1800);
      final target = find.semantics.byPredicate(
        (node) =>
            !node.isMergedIntoParent &&
            node.getSemanticsData().hasAction(SemanticsAction.decrease) &&
            // Not the edge of the list beside the page, which can be moved too.
            !node.getSemanticsData().value.endsWith('%'),
      );
      expect(
        target.evaluate().single.getSemanticsData().value,
        w.duration(20 * 60),
      );
      for (var i = 0; i < 12 && target.evaluate().isNotEmpty; i++) {
        tester.semantics.decrease(target);
        await tester.pump();
      }
      await settle(tester);
      if (width == phone) await press(tester, w.back);
      await press(tester, RegExp('^${w.time}\\b'));
      expect(words(tester), contains('over your target'));
    });

    walk('the report says who worked on what, $at', (tester) async {
      final kept = await studio.open(
        tester,
        'page=report',
        width: width,
        height: 2400,
      );
      void check(DateTime week) {
        final (:total, :lines) = read(kept, (c) {
          List<(String, int)> by(String who) =>
              c.crew.byProject(who, week: week);
          int sum(String who) => by(who).fold(0, (sum, p) => sum + p.$2);
          return (
            total: team.fold(0, (all, person) => all + sum(person.id)),
            lines: [
              for (final who in [
                for (final person in team) person.id,
                for (final agent in agents) agent.id,
              ])
                (
                  c.personName(who),
                  sum(who),
                  [for (final (_, minutes) in by(who)) minutes],
                ),
            ],
          );
        });
        // Hours and minutes keep together on a line by a space that doesn't break.
        final said = words(tester).replaceAll('\u{a0}', ' ');
        expect(
          said,
          matches(RegExp('${w.people}\\D{0,4}${w.duration(total)}')),
        );
        for (final (name, sum, projects) in lines) {
          // A look says a line cell by cell, or all of it at once.
          // It may say the name elsewhere on the page, too.
          final after = [
            for (final match in RegExp(
              '(^|: )$name(\$|,)',
              multiLine: true,
            ).allMatches(said))
              said
                  .substring(match.start)
                  .split('\n')
                  .take(projects.length + 3)
                  .join('\n'),
          ];
          // Every project of theirs, and then all of it.
          expect(
            after,
            contains(
              allOf([
                for (final minutes in [...projects, sum])
                  contains(w.duration(minutes)),
              ]),
            ),
            reason: '$name in\n$said',
          );
        }
      }

      check(mondayOf(studyToday));
      await press(tester, w.previousWeek);
      check(addDays(mondayOf(studyToday), -7));
    });

    walk('a file is added, opens, and comes back after Remove, $at', (
      tester,
    ) async {
      final kept = StintRepository(
        clock: () => studyMorning,
        chooseFiles: () async => [
          (name: 'canal-path.heic', size: 200000, data: null),
        ],
      );
      await studio.open(
        tester,
        'page=detail',
        width: width,
        height: 3000,
        repository: kept,
      );
      final before = kept.snapshot.attachments.length;
      final zone = tester.getRect(find.byType(FileDropTarget).last);
      final key = heard(tester).firstWhere(
        (node) =>
            node.getSemanticsData().hasAction(SemanticsAction.tap) &&
            zone.contains(placeOf(node).center),
      );
      tester.semantics.tap(find.semantics.byPredicate((n) => n == key));
      await settle(tester, 300);
      expect(kept.snapshot.attachments, hasLength(before + 1));
      // On its way, it can be stopped.
      expect(control(RegExp(RegExp.escape(w.cancelUpload))), findsOne);
      await settle(tester, 3500);
      expect(kept.snapshot.attachments.last.uploading, isFalse);
      await press(tester, starting('canal-path.heic'));
      expect(words(tester), contains(w.noPreview));
      await press(tester, starting(w.removeFile));
      expect(kept.snapshot.attachments, hasLength(before));
      expect(words(tester), contains(w.fileRemoved('canal-path.heic')));
      await press(tester, w.undo);
      expect(kept.snapshot.attachments, hasLength(before + 1));
    });

    walk('words begun in a chat and under a task are there again, $at', (
      tester,
    ) async {
      // Through Search, which every look has.
      Future<void> goTo(String name) async {
        await command(tester, LogicalKeyboardKey.keyK);
        await tester.enterText(find.byType(EditableText).last, name);
        await settle(tester);
        await press(tester, starting(name));
      }

      Finder begun(String words) => find.byWidgetPredicate(
        (widget) => widget is EditableText && widget.controller.text == words,
      );

      for (final (page, name, said) in [
        ('page=chat&id=noor', 'Noor Haddad', 'About the plates'),
        (
          width == phone ? 'page=comments' : 'page=detail',
          'Proof the studio map',
          'The door is',
        ),
      ]) {
        await studio.open(tester, page, width: width, height: 2400);
        final field = page.startsWith('page=chat')
            ? find.byType(EditableText).last
            : entryNamed(tester, w.writeComment);
        await tester.enterText(field, said);
        await tester.pump();
        await goTo(w.today);
        if (!talkStays || width == phone || !page.startsWith('page=chat')) {
          expect(begun(said), findsNothing, reason: page);
        }
        await goTo(name);
        if (width == phone && begun(said).evaluate().isEmpty) {
          await press(tester, starting(w.comments));
        }
        expect(begun(said), findsOne, reason: page);
      }
    });

    walk('a comment joins the others, $at', (tester) async {
      final kept = await studio.open(
        tester,
        width == phone ? 'page=comments' : 'page=detail',
        width: width,
        height: 3000,
      );
      expect(
        words(tester),
        contains('It’s marked in blue on the studio copy.'),
      );
      final field = find.bySemanticsLabel(starting(w.writeComment)).last;
      expect(tester.getSize(field).width, greaterThan(220));
      await write(tester, w.writeComment, 'On the map now.');
      await press(tester, starting(w.send));
      expect(kept.snapshot.comments.last.text.$1, 'On the map now.');
      expect(words(tester), contains('On the map now.'));
    });

    walk('tasks are narrowed by several projects, people and labels, '
        '$at', (tester) async {
      final kept = await studio.open(
        tester,
        'page=tasks',
        width: width,
        height: 3000,
      );
      await press(tester, starting(w.filters));
      await press(tester, 'Open studio');
      await press(tester, 'Field guide');
      for (final (field, options) in [
        (w.assignee, ['Maya Reed', 'Sam Okafor']),
        (w.labels, [w.labelName(Label.review)]),
      ]) {
        var opened = false;
        for (final option in options) {
          // A phone may have them in a field that opens.
          if (control(option).evaluate().isEmpty) {
            await press(tester, starting(field));
            opened = true;
          }
          await press(tester, option);
        }
        if (opened) await escape(tester);
      }
      // A wide window's change the tasks as they go.
      width == phone ? await press(tester, w.apply) : await escape(tester);
      final left = kept.snapshot.tasks.where(
        (t) =>
            {'studio', 'guide'}.contains(t.project) &&
            {'maya', 'sam'}.contains(t.assignee) &&
            t.labels.contains(Label.review),
      );
      final crew = read(
        kept,
        (c) => {for (final t in kept.snapshot.tasks) t.id: c.crew.stageOf(t)},
      );
      final said = words(tester);
      for (final task in kept.snapshot.tasks) {
        // A phone shows one stage at a time.
        if (crew[task.id] != Stage.todo) continue;
        expect(
          said.contains(w.text(task.title)),
          left.contains(task),
          reason: task.id,
        );
      }
      // Each is a chip that turns it off.
      await press(tester, RegExp(RegExp.escape(w.remove('Sam Okafor'))));
      expect(
        control(RegExp(RegExp.escape(w.remove('Sam Okafor')))),
        findsNothing,
      );
    });

    walk('several tasks are picked, deleted and taken back, $at', (
      tester,
    ) async {
      final kept = await studio.open(
        tester,
        'page=tasks&layout=list',
        width: width,
        height: 3000,
      );
      final before = kept.snapshot.tasks.length;
      const title = 'Send the materials list',
          other = 'Hang the courtyard signs';
      if (width == phone) {
        final row = control(starting(title), SemanticsAction.longPress);
        tester.semantics.longPress(row.last);
        await settle(tester);
      } else {
        final id = kept.snapshot.tasks
            .firstWhere((t) => t.title.$1 == title)
            .id;
        await press(tester, '${w.actions}${w.dot}$id');
      }
      await press(tester, w.selectSeveral);
      expect(words(tester), contains(w.selected(1)));
      await press(tester, starting(other));
      expect(words(tester), contains(w.selected(2)));
      await press(tester, w.delete);
      expect(kept.snapshot.tasks, hasLength(before - 2));
      await press(tester, w.undo);
      expect(kept.snapshot.tasks, hasLength(before));
    });

    walk('a project moves on and gets another budget, $at', (tester) async {
      final kept = await studio.open(
        tester,
        'page=project&id=guide',
        width: width,
        height: 1400,
      );
      if (width == phone) await press(tester, starting(w.aboutIt));
      ProjectPlan plan() => kept.snapshot.plans['guide']!;
      await press(tester, w.moveTo(ProjectStage.review));
      expect(plan().stage, ProjectStage.review);
      expect(control(w.moveTo(ProjectStage.delivered)), findsOne);
      await press(tester, w.undo);
      expect(plan().stage, ProjectStage.fieldwork);
      final used = read(kept, (c) => c.minutesOn('guide'));
      expect(words(tester), contains(w.budgetLeft(plan().budget - used)));
      await press(tester, w.editProject);
      await write(tester, w.budget, 'lots');
      await press(tester, w.save);
      expect(words(tester), contains(w.budgetError));
      await write(tester, w.budget, '700');
      await press(tester, w.save);
      expect(plan().budget, 700 * 60);
      expect(words(tester), contains(w.budgetLeft(700 * 60 - used)));
      await press(tester, w.undo);
      expect(plan().budget, 680 * 60);
    });

    walk('a task opened in a project\'s room leads back there, $at', (
      tester,
    ) async {
      await studio.open(
        tester,
        'page=project&id=guide',
        width: width,
        height: 1400,
      );
      final tabs = control(RegExp('^${w.tasks}')).evaluate().toList()
        ..sort((a, b) => placeOf(a).top.compareTo(placeOf(b).top));
      final tab = tabs.firstWhere(
        // Not the place of that name in the list beside the page.
        (n) => width == phone || placeOf(n).left > 240,
      );
      tester.semantics.tap(find.semantics.byPredicate((n) => n == tab));
      await settle(tester);
      await press(tester, RegExp('Edit the walking route'));
      expect(words(tester), contains(w.taskDetail));
      await press(tester, width == phone ? w.back : w.close);
      expect(words(tester), contains(w.taskStage(Stage.needsYou)));
      expect(words(tester), contains('Sequence the photographs'));
    });

    walk('the team is told with its work, its task and its week, $at', (
      tester,
    ) async {
      final kept = await studio.open(tester, 'page=team', width: width);
      final said = words(tester);
      for (final id in ['maya', 'sam', 'quill']) {
        expect(said, contains(read(kept, (c) => c.personName(id))));
        expect(said, contains(read(kept, (c) => c.roleOf(id))));
        expect(
          said,
          contains(w.weekHours(read(kept, (c) => c.crew.weekOf(id)))),
        );
      }
      expect(said, contains(w.nowOn('Edit the walking route')));
    });

    walk('what Settings sets stays through signing out, $at', (tester) async {
      await studio.open(tester, 'page=settings', width: width, height: 2400);
      // A setting is heard with what it is set to, after a colon or a comma.
      RegExp named(String name, [String to = '']) =>
          RegExp('^${RegExp.escape(name)}[:,] ${RegExp.escape(to)}');
      Future<void> set(String name, String to) async {
        await press(tester, named(name));
        await choose(tester, to);
        expect(control(named(name, to)), findsOne);
      }

      await set(w.appearance, w.appearanceName(Appearance.dark));
      // Not every look has a denser form.
      if (control(named(w.density)).evaluate().isNotEmpty) {
        await set(w.density, w.compact);
      }
      const ar = StintWords(StintLanguage.ar);
      await press(tester, named(w.languageLabel));
      await choose(tester, StintLanguage.ar.nativeName);
      await press(tester, ar.signOut);
      await press(tester, ar.cancel);
      await press(tester, ar.signOut);
      await press(tester, ar.signOut);
      expect(words(tester), contains(ar.signedOut));
      await press(tester, ar.returnToStudio);
      expect(words(tester), contains(ar.needsYou));
      // A look may draw a sign or a line beside the words.
      final page = tester.element(
        find.textContaining(ar.needsYou, findRichText: true).first,
      );
      expect(Directionality.of(page), TextDirection.rtl);
    });

    walk('the tour is started, walked and left, $at', (tester) async {
      await studio.open(tester, 'page=settings', width: width, height: 1800);
      await press(tester, w.takeTour);
      expect(words(tester), contains(w.tourSteps.first.$2));
      await escape(tester);
      expect(words(tester), isNot(contains(w.tourSteps.first.$2)));
      // Search starts it too.
      await command(tester, LogicalKeyboardKey.keyK);
      await tester.enterText(find.byType(EditableText).last, w.takeTour);
      await settle(tester);
      await press(tester, starting(w.takeTour));
      for (final (i, (_, body)) in w.tourSteps.indexed) {
        expect(words(tester), contains(body));
        if (i < w.tourSteps.length - 1) await press(tester, 'Next');
      }
      await press(tester, 'Done');
      expect(words(tester), isNot(contains(w.tourSteps.last.$2)));
      expect(words(tester), contains(w.needsYou));
    });
  }

  testWidgets('a screen reader hears each control that Tab reaches', (
    tester,
  ) async {
    Future<Set<String>> heardOn(String page) async {
      await studio.open(tester, 'page=$page', width: desktop, height: 900);
      final said = <String>{};
      final silent = <String>{};
      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump(const Duration(milliseconds: 50));
        final focus = FocusManager.instance.primaryFocus;
        if (focus == null || focus is FocusScopeNode) continue;
        final here = [
          for (final node in heard(tester))
            if (node.getSemanticsData() case final data
                when data.flagsCollection.isFocused == Tristate.isTrue)
              data.label.isEmpty ? data.tooltip : data.label,
        ];
        said.addAll(here);
        if (here.isNotEmpty) continue;
        final words = find.descendant(
          of: find.byElementPredicate((element) => element == focus.context),
          matching: find.byType(RichText),
        );
        silent.add(
          [
            for (final text in tester.widgetList<RichText>(words))
              text.text.toPlainText(),
          ].join(' '),
        );
      }
      expect(silent, isEmpty, reason: page);
      return said;
    }

    await heardOn('settings');
    // All tasks, a filter with its chip.
    expect(
      await heardOn('tasks&layout=list&status=all'),
      contains(w.remove(w.statusName(TaskStatus.all))),
    );
  });

  testWidgets(
    'the filters\' status and order are a Tab stop each, and the '
    'arrow keys choose',
    skip: filterStopsUnless != null,
    (tester) async {
      await studio.open(
        tester,
        'page=tasks&layout=list',
        width: desktop,
        height: 1600,
      );
      await press(tester, starting(w.filters));
      for (final names in [
        [for (final status in TaskStatus.values) w.statusName(status)],
        [for (final sort in TaskSort.values) w.sortName(sort)],
      ]) {
        List<SemanticsData> options() => [
          for (final node in heard(tester))
            if (node.getSemanticsData() case final data
                when names.contains(data.label) &&
                    (data.flagsCollection.isChecked != CheckedState.none ||
                        data.flagsCollection.isSelected != Tristate.none))
              data,
        ];
        // A select has them in a list that it opens.
        if (options().length < names.length) continue;
        String? focused() => options()
            .where((data) => data.flagsCollection.isFocused == Tristate.isTrue)
            .map((data) => data.label)
            .firstOrNull;
        String? chosen() => options()
            .where(
              (data) =>
                  data.flagsCollection.isChecked == CheckedState.isTrue ||
                  data.flagsCollection.isSelected == Tristate.isTrue,
            )
            .map((data) => data.label)
            .firstOrNull;
        Future<void> tab() async {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump(const Duration(milliseconds: 50));
        }

        final stops = <String>{};
        for (var i = 0; i < 60; i++) {
          await tab();
          if (focused() case final name?) stops.add(name);
        }
        expect(stops, {chosen()}, reason: 'the stops in $names');
        // A screen reader hears one of a set.
        expect(
          [
            for (final data in options())
              if (!data.flagsCollection.isInMutuallyExclusiveGroup) data.label,
          ],
          isEmpty,
          reason: 'no radio buttons in $names',
        );
        for (var i = 0; i < 60 && focused() == null; i++) {
          await tab();
        }
        for (final key in [
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowUp,
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowLeft,
        ]) {
          final before = chosen();
          await tester.sendKeyEvent(key);
          await settle(tester, 300);
          expect(chosen(), isNot(before), reason: '${key.keyLabel} in $names');
        }
      }
    },
  );

  testWidgets('a phone unfolds the latest day, a wide window every day', (
    tester,
  ) async {
    const latest = 'Check the evening lighting';
    // Not the task under the timer, which stands over the week.
    const first = 'Edit the walking route';
    await studio.open(tester, 'page=time', height: 2400);
    expect(words(tester), contains(latest));
    expect(words(tester), isNot(contains(first)));
    await press(tester, starting(w.dayHeading(DateTime(2026, 11, 16))));
    expect(words(tester), allOf(contains(first), contains(latest)));
    await studio.open(tester, 'page=time', width: desktop, height: 2400);
    expect(words(tester), allOf(contains(first), contains(latest)));
  });

  testWidgets('arrow keys walk the days, and Enter folds one', (tester) async {
    const thursday = 'Pack the welcome table';
    await studio.open(tester, 'page=time', width: desktop, height: 2400);
    expect(words(tester), contains(thursday));
    final heading = w.dayHeading(DateTime(2026, 11, 20));
    bool there() => heard(tester).any((node) {
      final data = node.getSemanticsData();
      return data.label.startsWith(heading) &&
          data.flagsCollection.isFocused == Tristate.isTrue;
    });
    for (var i = 0; i < 60 && !there(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(there(), isTrue, reason: 'Tab reaches the latest day');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(words(tester), isNot(contains(thursday)));
    expect(words(tester), contains('Check the evening lighting'));
  });

  testWidgets('a phone\'s bar says what waits for Maya herself', (
    tester,
  ) async {
    final kept = await studio.open(tester, 'page=today');
    final waiting = read(kept, (c) => c.crew.needs.length);
    expect(
      words(tester),
      contains(
        RegExp('${w.today},? ${RegExp.escape(w.questionCount(waiting))}\n'),
      ),
    );
    // What an agent wrote stands in its row.
    for (final place in [Place.projects, Place.chats]) {
      expect(words(tester), contains('\n${w.nameOf(place)}\n'));
    }
  });

  testWidgets('the list of tasks makes room for the one that opens', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks&layout=list', width: desktop);
    const title = 'Edit the walking route';
    Offset row() => tester.getRect(find.text(title).first).topLeft;
    double end() =>
        placeOf(control(starting('${w.actions}${w.dot}ST-102')).evaluate().last)
            .right;
    final before = row(), wide = end();
    await press(tester, starting(title));
    expect(words(tester), contains(w.taskDetail));
    // A look may latch a chosen row into its plate by a hair.
    expect(
      (row() - before).distance,
      lessThan(1),
      reason: 'the row that was pressed stays',
    );
    expect(end(), lessThan(wide - 400));
    // It closes as it opened: the task stands where it was until the list
    // covers it, and nobody reaches it there.
    final task = find.byType(OpenedPage);
    final stood = tester.getRect(task), narrow = end();
    tester.semantics.tap(control(w.close).last);
    for (var at = 0; at < 30 && end() <= narrow; at++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(end(), inExclusiveRange(narrow, wide));
    expect(task, findsOne, reason: 'the task went at once');
    expect(tester.getRect(task), rectMoreOrLessEquals(stood, epsilon: .5));
    expect(words(tester), isNot(contains(w.taskDetail)));
    await settle(tester);
    expect(end(), wide);
    expect(task, findsNothing);
  });

  testWidgets(
    'Tab goes through a task\'s words before the fields beside them',
    (tester) async {
      await studio.open(tester, 'page=detail', width: desktop, height: 1200);
      final stops = <FocusNode>[], sides = <double>[];
      while (true) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump(const Duration(milliseconds: 50));
        final node = FocusManager.instance.primaryFocus!;
        if (stops.contains(node)) break;
        stops.add(node);
        switch (StintPane.of(node.context!)) {
          case StintPaneKind.detail || StintPaneKind.side:
            sides.add(node.rect.left);
          case _:
        }
      }
      // After what the page's head offers come the words, then the fields, and
      // the words are not come back to.
      // A field's name may stand before it, on its line.
      final name = find.text(w.assignee).evaluate().lastOrNull;
      final edge = math.min(
        placeOf(control(starting(w.assignee)).evaluate().last).left,
        name == null
            ? double.infinity
            : tester.getRect(find.byWidget(name.widget)).left,
      );
      bool isField(double left) => left >= edge - 40;
      final first = sides.indexWhere((left) => !isField(left));
      final fields = sides.indexWhere(isField, first);
      expect(fields - first, greaterThan(2), reason: '$sides');
      expect(sides.skip(fields).every(isField), isTrue, reason: '$sides');
    },
  );

  testWidgets('a phone\'s comments are counted until they are opened', (
    tester,
  ) async {
    await studio.open(tester, 'page=detail');
    expect(words(tester), contains(w.unreadCount(2)));
    await press(tester, starting(w.comments));
    await press(tester, starting(w.details));
    expect(words(tester), isNot(contains(w.unreadCount(2))));
  });

  testWidgets('the field of a talk stays over a phone\'s keyboard', (
    tester,
  ) async {
    await studio.open(tester, 'page=chat&id=quill');
    final field = find.byType(EditableText).last;
    await tester.showKeyboard(field);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await settle(tester);
    expect(tester.getRect(field).bottom, lessThan(874 - 336));
    // Its tools may stand under its words.
    expect(tester.getRect(field).bottom, greaterThan(874 - 336 - 112));
  });
}
