import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart'
    show StudioScope, TalkView, TaskPage, UnderViews;
import 'package:ui_core/ui_core.dart' show RawButton;

import 'ready.dart';
import 'screen.dart' show letWork, settle;

/// Holds an edition's Stint against an iPhone: 402 by 874, 62 of it under the
/// status bar and 34 under the home bar, with a keyboard of 328.
///
/// Nothing stands under the two bars, a page keeps the status bar's room once,
/// what is typed in stands over the keyboard, a sheet covers the navigation bar and keeps clear of the status bar with
/// the keyboard up, and a swipe from the edge goes back from a task and a project.
///
/// [pages] are the pages looked at for the first of these, and [talk] the one
/// with the field an agent is asked in. With [keepsChanges] a task keeps what is
/// changed by itself, and only a new one asks before it is left.
void checkPhone({
  required Widget Function(StintLaunch launch, StintRepository repository) app,
  Future<void> Function()? loadFonts,
  String talk = 'assistant',
  bool keepsChanges = false,

  /// Whether the bar slides out at the window's foot as something opens.
  bool barSlides = true,

  /// The round button above the bar, in an edition that has one there.
  Type? button,

  /// How a finger leaves a new task that isn't a page: by default a swipe from
  /// the edge.
  Future<void> Function(WidgetTester tester)? leaveNew,
  List<String> pages = const [
    'today',
    'tasks',
    'detail',
    'comments',
    'projects',
    'project',
    'time',
    'report',
    'assistant',
    'settings',
  ],
}) {
  const w = StintWords();
  const window = Size(402, 874);
  const top = 62.0, home = 34.0, keyboard = 328.0;
  const phone = TargetPlatformVariant({TargetPlatform.iOS});

  late StintRepository repository;

  Future<void> open(
    WidgetTester tester,
    String page, {
    double status = top,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = window
      ..padding = FakeViewPadding(top: status, bottom: home)
      ..viewPadding = FakeViewPadding(top: status, bottom: home);
    addTearDown(tester.view.reset);
    await makeReady(tester, loadFonts);
    final launch = StintLaunch.fromUri(
      Uri.parse('https://stint.example/?page=$page'),
    );
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(const SizedBox());
    repository = StintRepository(clock: () => studyMorning);
    await tester.pumpWidget(app(launch.sharing(settings), repository));
    await tester.pumpAndSettle();
  }

  Future<void> raise(WidgetTester tester) async {
    for (final height in [80.0, 240.0, keyboard]) {
      tester.view
        ..viewInsets = FakeViewPadding(bottom: height)
        ..padding = const FakeViewPadding(top: top);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  // The words drawn on the screen, each where it stands.
  Iterable<(String, Rect)> drawn(WidgetTester tester) sync* {
    for (final element in find.byType(RichText).evaluate()) {
      final box = element.renderObject! as RenderBox;
      final words = (element.widget as RichText).text.toPlainText().trim();
      if (words.isEmpty || !box.hasSize || box.size.isEmpty) continue;
      final hit = find.byElementPredicate((e) => e == element).hitTestable();
      if (hit.evaluate().isEmpty) continue;
      yield (words, box.localToGlobal(Offset.zero) & box.size);
    }
  }

  // The words of a control, however the edition writes them.
  FinderBase<SemanticsNode> control(Pattern label) =>
      find.semantics.byPredicate((node) {
        if (node.isMergedIntoParent) return false;
        final data = node.getSemanticsData();
        final said = (data.label.isEmpty ? data.tooltip : data.label).trim();
        return data.hasAction(SemanticsAction.tap) && said.startsWith(label);
      }, describeMatch: (_) => 'control "$label"');

  if (barSlides) {
    testWidgets('the bar leaves as a task opens and comes back as it closes, over '
        'a page that is laid out once', (tester) async {
      await open(tester, 'tasks');
      final host = tester
          .widget<StudioScope>(find.byType(StudioScope).first)
          .host
          .currentState!;
      final page = find.byType(PageTurn).first;

      // How far down the places at the foot stand, by the names they show or by
      // what a screen reader calls their signs, also below the window; null where
      // there are none.
      final names = {for (final p in Place.bar) w.place(p).toLowerCase()};
      double? bar() {
        final tops = [
          for (final element in tester.allElements)
            if (switch (element.widget) {
                  final RichText words => words.text.toPlainText(),
                  final RawButton sign => sign.semanticLabel?.split(',').first,
                  _ => null,
                }
                case final name? when names.contains(name.trim().toLowerCase()))
              if (element.renderObject case final RenderBox box
                  when box.hasSize)
                if (box.localToGlobal(Offset.zero).dy case final top
                    when top > window.height - 120)
                  top,
        ];
        return tops.isEmpty ? null : tops.reduce(math.max);
      }

      expect(bar(), isNotNull);
      final buttons = <int>{};
      Future<(Set<double> pages, Set<double> bars)> change(
        void Function() act,
      ) async {
        final pages = {tester.getSize(page).height}, bars = <double>{?bar()};
        void see() {
          pages.add(tester.getSize(page).height);
          if (bar() case final at?) bars.add(at);
          final round = button == null
              ? const <Element>[]
              : find.byType(button).evaluate();
          for (final element in round) {
            final box = element.renderObject! as RenderBox;
            buttons.add(
              box.localToGlobal(box.size.center(Offset.zero)).dy.round(),
            );
          }
        }

        see();
        act();
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          see();
        }
        await tester.pumpAndSettle();
        return (pages, bars);
      }

      final task = host.c.openTasks.first;
      for (final (way, act) in [
        ('as a task opens', () => host.open(task)),
        ('as it closes', () => host.leaveTask()),
      ]) {
        final (pages, bars) = await change(act);
        expect(
          pages.length,
          lessThanOrEqualTo(2),
          reason: '$way, a page $pages',
        );
        expect(bars.length, greaterThan(3), reason: '$way, a bar at $bars');
        expect(
          bar() ?? double.infinity,
          host.opened ? greaterThan(window.height) : lessThan(window.height),
          reason: way,
        );
      }
      expect(buttons, hasLength(button == null ? 0 : 1));
    }, variant: phone);
  }

  // Begins a [thing] from its page's head, or, where the button for that stands
  // beside the bar, from there by its [short] name.
  Future<void> begin(WidgetTester tester, String thing, String short) async {
    final there = control(thing).evaluate().isNotEmpty;
    for (final label in there ? [thing] : [w.startNew, short]) {
      tester.semantics.tap(control(label).first);
      await tester.pumpAndSettle();
    }
  }

  Finder typed(String text) => find.byWidgetPredicate(
    (widget) => widget is EditableText && widget.controller.text == text,
    description: 'a field with "$text"',
  );

  for (final page in pages) {
    testWidgets('nothing of $page stands under a phone\'s bars', (
      tester,
    ) async {
      await open(tester, page);
      final places = {for (final p in Place.bar) w.place(p).toLowerCase()};
      for (final (words, place) in drawn(tester)) {
        expect(
          place.top,
          greaterThanOrEqualTo(top - 4),
          reason: '"$words" stands under the status bar.',
        );
        if (places.contains(words.toLowerCase()) && place.top > 700) {
          expect(
            place.bottom,
            lessThanOrEqualTo(window.height - home + 2),
            reason: 'The tab "$words" stands under the home bar.',
          );
        }
      }
    }, variant: phone);
  }

  testWidgets("a page keeps the status bar's room once", (tester) async {
    for (final page in pages) {
      Future<double> first(double status) async {
        await open(tester, page, status: status);
        return drawn(tester).map((words) => words.$2.top).reduce(math.min);
      }

      expect(
        await first(top) - await first(0),
        lessThanOrEqualTo(top + 2),
        reason: 'The first words of $page stand too low.',
      );
    }
  }, variant: phone);

  for (final page in ['comments', talk]) {
    testWidgets('the field of $page stands over a phone\'s keyboard', (
      tester,
    ) async {
      await open(tester, page);
      final field = find.byType(EditableText).last;
      await tester.enterText(field, 'On the map now.');
      await tester.pumpAndSettle();
      final focus = FocusManager.instance.primaryFocus;
      await raise(tester);
      final line = tester.getRect(find.byType(EditableText).last);
      const edge = 874 - keyboard;
      expect(line.bottom, lessThanOrEqualTo(edge));
      // A row of buttons under the field at the most, and no gap of a bar's
      // height.
      expect(line.bottom, greaterThan(edge - 110));
      expect(FocusManager.instance.primaryFocus, same(focus));
      expect(typed('On the map now.'), findsOneWidget);
    }, variant: phone);
  }

  for (final letters in [1.0, 2.0]) {
    testWidgets('the views of a task keep their place over its comments, '
        'letters ${letters}x', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = letters;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, 'detail');
      final page = find.byType(UnderViews);
      Finder views() => find.byWidget(tester.widget<UnderViews>(page).views);
      final own = views().evaluate().single, before = tester.getRect(views());
      final comments = [
        for (final comment in repository.snapshot.comments)
          w.text(comment.text),
      ];

      // The views are the same ones in the same place, and the page stands at its
      // end, with what was said last between them and the field.
      void expectAtItsEnd(String when) {
        expect(views().evaluate().single, same(own), reason: 'New ones $when.');
        final place = tester.getRect(views());
        expect(place.topLeft, before.topLeft, reason: when);
        expect(place.width, before.width, reason: when);
        final said = find.descendant(
          of: page,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is RichText &&
                comments.any(widget.text.toPlainText().contains),
          ),
        );
        final end = [
          for (final words in said.evaluate())
            tester.getRect(find.byWidget(words.widget)).bottom,
        ].reduce(math.max);
        final field = tester.getRect(find.byType(EditableText).last);
        expect(end, greaterThan(place.bottom), reason: 'It is gone $when.');
        expect(end, lessThan(field.top - 14), reason: 'It is covered $when.');
        final scroll = Scrollable.of(said.evaluate().first).position;
        expect(scroll.pixels, moreOrLessEquals(scroll.maxScrollExtent));
      }

      tester.semantics.tap(control(w.comments).last);
      await tester.pumpAndSettle();
      expectAtItsEnd('over the comments');
      await tester.showKeyboard(find.byType(EditableText).last);
      await raise(tester);
      expectAtItsEnd('with the keyboard up');
    }, variant: phone);
  }

  testWidgets('the notes of a task come over a low phone\'s keyboard', (
    tester,
  ) async {
    const low = 600.0;
    await open(tester, 'detail');
    tester.view.physicalSize = Size(window.width, low);
    await tester.pumpAndSettle();
    final notes = typed(w.text(repository.snapshot.tasks.first.notes));
    // The end of what is written, which the keyboard comes to stand over.
    await tester.tapAt(tester.getBottomLeft(notes) + const Offset(40, -8));
    await tester.pumpAndSettle();
    final field = tester.state<EditableTextState>(notes);
    expect(field.widget.focusNode.hasFocus, isTrue);
    double foot() {
      final words = field.renderEditable;
      final caret = words.getLocalRectForCaret(words.selection!.extent);
      return words.localToGlobal(caret.bottomLeft).dy;
    }

    expect(foot(), greaterThan(low - keyboard), reason: 'It tests nothing.');
    await raise(tester);
    expect(foot(), lessThanOrEqualTo(low - keyboard));
    expect(
      foot(),
      greaterThan(
        tester
            .getRect(
              find.byWidget(
                tester.widget<UnderViews>(find.byType(UnderViews)).views,
              ),
            )
            .bottom,
      ),
    );
  }, variant: phone);

  testWidgets('a new task that is made goes as it was written', (tester) async {
    await open(tester, 'tasks');
    await begin(tester, w.newTask, w.aTask);
    final page = find.byType(TaskPage);
    await tester.enterText(
      find.descendant(of: page, matching: find.byType(EditableText)).first,
      'Hang the guide proofs',
    );
    await tester.pumpAndSettle();
    tester.semantics.tap(control(w.createTask).last);
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 30));
      expect(
        find.descendant(of: page, matching: find.byType(UnderViews)),
        findsNothing,
        reason: 'It turns into the page of a task that is there.',
      );
    }
    await tester.pumpAndSettle();
    expect(page, findsNothing);
    expect(
      repository.snapshot.tasks.map((task) => w.text(task.title)),
      contains('Hang the guide proofs'),
    );
  }, variant: phone);

  testWidgets('Add entry keeps clear of the status bar over a keyboard', (
    tester,
  ) async {
    await open(tester, 'time');
    await begin(tester, w.addEntry, w.anEntry);
    await tester.pumpAndSettle();
    final field = find.byType(EditableText).last;
    await tester.ensureVisible(field);
    await tester.showKeyboard(field);
    await raise(tester);
    for (final (words, place) in drawn(tester)) {
      expect(
        place.top,
        greaterThanOrEqualTo(top - 4),
        reason: '"$words" stands under the status bar.',
      );
    }
    expect(
      tester.getRect(find.byType(EditableText).last).bottom,
      lessThanOrEqualTo(874 - keyboard),
    );
  }, variant: phone);

  testWidgets('a sheet covers the navigation bar', (tester) async {
    await open(tester, 'time');
    final places = {for (final p in Place.bar) w.place(p).toLowerCase()};
    final bar = [
      for (final (words, place) in drawn(tester))
        if (places.contains(words.toLowerCase()) && place.top > 700)
          (words, place.center),
    ];
    await begin(tester, w.addEntry, w.anEntry);
    // What lies beside a sheet is the barrier behind it, dimmed or not.
    final behind = {
      for (final barrier in find.byType(ModalBarrier).evaluate())
        barrier.renderObject,
    };
    for (final (words, place) in bar) {
      expect(
        tester
            .hitTestOnBinding(place)
            .path
            .map((hit) => hit.target)
            .where(behind.contains),
        isEmpty,
        reason: 'The tab "$words" shows beside the sheet.',
      );
    }
  }, variant: phone);

  testWidgets("a talk is what its page's top is asked for", (tester) async {
    await open(tester, 'project');
    final said = tester
        .stateList<ScrollableState>(
          find.descendant(
            of: find.byType(TalkView),
            matching: find.byType(Scrollable),
          ),
        )
        .firstWhere((list) => list.position.axis == Axis.vertical)
        .position;
    expect(said.maxScrollExtent, greaterThan(0));
    expect(said.pixels, moreOrLessEquals(said.maxScrollExtent));
    // What a tap on the status bar moves, in the looks that hear one.
    final page = PrimaryScrollController.of(
      tester.element(find.byType(TalkView)),
    );
    expect(page.positions, [said]);
  }, variant: phone);

  testWidgets("a talk's suggestions answer up to the screen's edges", (
    tester,
  ) async {
    Future<(ScrollPosition, List<(String, Rect)>)> offers() async {
      await open(tester, talk);
      final field = tester.getTopLeft(find.byType(EditableText).last);
      // The row that goes on past the screen, right over the field.
      final row = tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .lastWhere((row) {
            final box = row.context.findRenderObject()! as RenderBox;
            return row.position.axis == Axis.horizontal &&
                row.position.maxScrollExtent > 0 &&
                box.localToGlobal(Offset.zero).dy < field.dy;
          });
      final words = find.descendant(
        of: find.byElementPredicate((e) => e == row.context),
        matching: find.byType(RichText),
      );
      return (
        row.position,
        [
          for (final element in words.evaluate())
            if ((element.widget as RichText).text.toPlainText().contains(' '))
              (
                (element.widget as RichText).text.toPlainText(),
                tester.getRect(find.byElementPredicate((e) => e == element)),
              ),
        ],
      );
    }

    // Pulled from either edge, the row comes along.
    var (position, shown) = await offers();
    await tester.dragFrom(
      Offset(window.width - 2, shown.first.$2.center.dy),
      const Offset(-60, 0),
    );
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));

    // What stands at an edge is pressed there. A row little wider than the screen
    // may have nothing but its own end at one of them.
    var pressed = 0;
    for (final at in [2.0, window.width - 2]) {
      (position, shown) = await offers();
      double pulled(Rect words) => (words.center.dx - at).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      final there = shown
          .where(
            (offer) =>
                offer.$2.left - pulled(offer.$2) < at &&
                offer.$2.right - pulled(offer.$2) > at,
          )
          .firstOrNull;
      if (there == null) continue;
      pressed++;
      final (name, place) = there;
      position.jumpTo(pulled(place));
      await tester.pumpAndSettle();
      await tester.tapAt(Offset(at, place.center.dy));
      await settle(tester);
      expect(
        drawn(tester).where(
          (words) =>
              // Some looks set a button in capitals.
              words.$1.toLowerCase().contains(name.toLowerCase()) &&
              words.$2.bottom < place.top - 20,
        ),
        isNotEmpty,
        reason: 'Pressed at $at, "$name" is asked.',
      );
      await letWork(tester);
    }
    expect(pressed, greaterThan(0));
  }, variant: phone);

  // A finger from the screen's start edge most of the way over.
  Future<void> swipe(WidgetTester tester) async {
    await tester.flingFrom(const Offset(4, 420), const Offset(300, 0), 1200);
    await tester.pumpAndSettle();
  }

  // Without the counts of what is new: a page that was opened has been read.
  final letter = RegExp(r'\p{L}', unicode: true);
  Set<String> words(WidgetTester tester) => {
    for (final (words, _) in drawn(tester))
      if (words.contains(letter)) words,
  };

  for (final (page, under) in [
    ('detail', 'tasks'),
    ('project', 'projects'),
    ('settings', 'today'),
  ]) {
    testWidgets('a swipe goes back from $page to $under', (tester) async {
      await open(tester, under);
      final list = words(tester);
      await open(tester, page);
      expect(words(tester), isNot(list));
      await swipe(tester);
      expect(words(tester), list);
    }, variant: phone);
  }

  if (keepsChanges) {
    testWidgets('a swipe keeps what was changed on a task', (tester) async {
      await open(tester, 'detail');
      final before = [
        for (final t in repository.snapshot.tasks) w.text(t.title),
      ];
      await tester.enterText(typed('Proof the studio map'), 'Proof the map');
      // At once, before the task has kept it by itself.
      await tester.pump();
      await swipe(tester);
      expect(typed('Proof the map'), findsNothing);
      expect(repository.snapshot.tasks.map((task) => w.text(task.title)), [
        for (final title in before)
          title == 'Proof the studio map' ? 'Proof the map' : title,
      ]);
    }, variant: phone);
  }

  testWidgets('a swipe asks first where changes would be lost', (tester) async {
    if (keepsChanges) {
      await open(tester, 'tasks');
      await begin(tester, w.newTask, w.aTask);
      await tester.pumpAndSettle();
      // The first a finger reaches: a form on a sheet has others behind it.
      final title = find.byType(EditableText).hitTestable().first;
      await tester.enterText(title, 'Proof the map');
    } else {
      await open(tester, 'detail');
      await tester.enterText(typed('Proof the studio map'), 'Proof the map');
    }
    await tester.pumpAndSettle();
    await (leaveNew ?? swipe)(tester);
    expect(typed('Proof the map'), findsOneWidget);
    expect(
      words(tester).map((word) => word.toLowerCase()),
      contains(contains(w.discard.toLowerCase())),
    );
  }, variant: phone);
}
