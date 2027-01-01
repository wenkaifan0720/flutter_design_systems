import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'deal.dart';
import 'screen.dart';

/// A sign without a face that ends a line may end on the line's edge, its slot
/// over it. All of the slot hears a press then: a finger just past the edge, too.
/// The way to a question's talk, the pencil of a project and the dots of a task.
void checkEnds(StudioTester studio, {String design = ''}) {
  // Each on a phone and in a wide window, one of them in Arabic.
  final turn = turnOf(design);
  for (final (width, language) in [
    (402.0, StintLanguage.en),
    (402.0, StintLanguage.ar),
    (1440.0, StintLanguage.en),
    (1440.0, StintLanguage.ar),
  ]) {
    final w = StintWords(language), phone = width < 600;
    int fields(WidgetTester tester) =>
        find.byType(EditableText).evaluate().length;
    final first = (width < 600) == (language == StintLanguage.en);
    for (final (i, (name, query, before, sign, done)) in [
      (
        'the way to a talk',
        'today',
        null,
        starting(w.openTheTalkIn('').trim()),
        (WidgetTester tester) => fields(tester) > 0,
      ),
      (
        'a project\'s pencil',
        'project&id=guide',
        // A tab may say which of how many it is.
        phone ? starting(w.aboutIt) : null,
        starting(w.editProject),
        (WidgetTester tester) => fields(tester) > 1,
      ),
      if (!phone)
        (
          'a task\'s dots',
          'tasks&layout=list',
          null,
          starting(w.actions),
          (WidgetTester tester) => words(tester).contains(w.selectSeveral),
        ),
    ].indexed) {
      if ((turn + i).isEven != first) continue;
      testWidgets('all of the slot of $name hears a press, at '
          '${width.round()} in ${language.name}', (tester) async {
        for (final from in [0.0, 1.0]) {
          await studio.open(
            tester,
            'page=$query&lang=${language.name}',
            width: width,
          );
          if (before != null) await press(tester, before);
          expect(done(tester), isFalse);
          final slot = placeOf(control(sign).evaluate().first).deflate(1);
          await tester.tapAt(
            Offset(slot.left + slot.width * from, slot.center.dy),
          );
          await settle(tester);
          expect(done(tester), isTrue, reason: '$from of the way along');
        }
      });
    }
  }
}

/// A face one presses at the end of a row ends as far from the edge as the row
/// begins: dots may reach over the edge with their slot, a face is all drawn. The edges
/// are those of the line over the tasks, or of the [card] of a look that has none
/// (`newTaskInBar`).
void checkFacesAtEnds(StudioTester studio, {Finder? card}) {
  const w = StintWords();
  testWidgets('a sign keeps its room in a face in large text', (tester) async {
    for (final size in [24.0, 36.0]) {
      // The face's width, what each thing in it has of that, and how much the
      // look says a face grows.
      Future<(double, List<double>, double)> shares(int scale) async {
        await studio.open(tester, 'page=today&scale=$scale', width: 402);
        const key = ValueKey('the face');
        var growth = 1.0;
        final entry = OverlayEntry(
          builder: (context) {
            growth = context.kit.faceGrowth(context);
            return Center(
              child: KeyedSubtree(
                key: key,
                child: context.kit.face(context, 'pin', size: size),
              ),
            );
          },
        );
        tester.state<OverlayState>(find.byType(Overlay).first).insert(entry);
        await tester.pump();
        final face = tester.renderObject<RenderBox>(find.byKey(key));
        final wide = face.size.width, shares = <double>[];
        void look(RenderObject part) {
          if (part is RenderBox) shares.add(part.size.longestSide / wide);
          part.visitChildren(look);
        }

        face.visitChildren(look);
        entry.remove();
        await tester.pump();
        entry.dispose();
        return (wide, shares, growth);
      }

      final (wide, own, _) = await shares(1);
      final (large, now, growth) = await shares(2);
      // A face that is written, as in Terminal, grows as its letters do.
      expect(large, inInclusiveRange(wide, wide * math.max(1.5, growth) + 1));
      expect(now, hasLength(own.length));
      for (final (i, share) in now.indexed) {
        expect(share, lessThan(own[i] + .06), reason: 'part $i at $size');
      }
    }
  });

  for (final width in [402.0, 834.0, 1440.0]) {
    testWidgets('a face at the end of a row keeps off the edge at '
        '${width.round()}', (tester) async {
      await studio.open(tester, 'page=today', width: width);
      tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!
        ..roomViews['guide'] = RoomView.tasks
        ..openRoom('guide');
      await settle(tester);
      final slot = tester.getRect(find.byType(GiveTo).first);
      // What hears the press may run past what is drawn.
      final past = tester.element(find.byType(GiveTo).first).kit.faceInset;
      final face = slot.topLeft & Size(slot.width - past, slot.height);
      final on = card == null
          ? null
          : tester.getRect(
              find
                  .ancestor(of: find.byType(GiveTo).first, matching: card)
                  .first,
            );
      final edge =
          on?.right ??
          placeOf(control(starting(w.newTask)).evaluate().last).right;
      final start =
          on?.left ??
          tester
              .getRect(
                find.textContaining(w.openTaskCount(0).substring(2)).first,
              )
              .left;
      final marks = [
        for (final box in tester.allRenderObjects.whereType<RenderBox>())
          if (box.attached && box.hasSize && box.size.width <= 48)
            if (box.localToGlobal(Offset.zero) & box.size case final at
                when at.width >= 8 &&
                    at.right < face.left &&
                    at.left >= start - 1 &&
                    (at.center.dy - face.center.dy).abs() <= 3)
              at.left,
      ];
      // A row that begins with its words begins where the page does.
      final inset = marks.isEmpty ? 0 : marks.reduce(math.min) - start;
      expect(edge - face.right, greaterThan(inset - 8));
    }, variant: deviceAt(width));
  }
}

/// All four stages of the tasks stand side by side in a laptop's window: the last
/// one isn't cut at the window's edge.
void checkBoard(StudioTester studio) {
  testWidgets('the four stages of the board fit in a laptop\'s window', (
    tester,
  ) async {
    for (final width in [1280.0, 1366.0]) {
      await studio.open(tester, 'page=tasks', width: width);
      final last = RegExp(const StintWords().done, caseSensitive: false);
      expect(find.textContaining(last), findsWidgets);
      for (final scrollable in tester.stateList<ScrollableState>(
        find.byType(Scrollable),
      )) {
        if (scrollable.widget.axis != Axis.horizontal) continue;
        expect(
          scrollable.position.maxScrollExtent,
          lessThanOrEqualTo(.5),
          reason: 'at ${width.round()}',
        );
      }
    }
  });
  testWidgets('the switch over the tasks is as wide as its names', (
    tester,
  ) async {
    for (final width in [700.0, 1024.0, 1440.0]) {
      await studio.open(tester, 'page=tasks', width: width);
      final host = tester
          .widget<StudioScope>(find.byType(StudioScope).first)
          .host
          .currentState!;
      expect(
        tester.getSize(find.byKey(host.taskViews)).width,
        lessThan(400),
        reason: 'at ${width.round()}',
      );
    }
  });
}

/// In a low window the chats begin under the foot of the side list: the row of the
/// one that is open comes into sight whole.
void checkOpenRow(StudioTester studio) {
  testWidgets('the row of an open chat stands whole in sight', (tester) async {
    await studio.open(tester, 'page=chat', width: 1280, height: 650);
    final host = tester
        .widget<StudioScope>(find.byType(StudioScope).first)
        .host
        .currentState!;
    var seen = 0;
    for (final talk in [...host.crew.chats]) {
      host.openTalk(talk.id);
      await settle(tester);
      final row = find.byWidgetPredicate(
        (widget) => widget is StintOpenRow && widget.open,
      );
      // Some lists leave out the agents, which stand elsewhere.
      if (row.evaluate().isEmpty) continue;
      seen++;
      final at = tester.getRect(row);
      final list = tester.getRect(
        find.ancestor(of: row, matching: find.byType(Scrollable)).first,
      );
      expect(at.top, greaterThanOrEqualTo(list.top), reason: talk.id);
      expect(at.bottom, lessThanOrEqualTo(list.bottom), reason: talk.id);
    }
    expect(seen, greaterThan(1));
  });
}

/// The two ways out of a new project stand in sight in a laptop's window, under
/// the fields: where these are higher than the dialog, they scroll.
void checkNewProject(StudioTester studio) {
  testWidgets('the ways out of a new project stay in sight', (tester) async {
    const w = StintWords();
    final whole = <String, double>{};
    for (final height in [1600.0, 900.0, 720.0]) {
      await studio.open(tester, 'page=projects', width: 1280, height: height);
      tester
          .widget<StudioScope>(find.byType(StudioScope).first)
          .host
          .currentState!
          .newProject();
      await settle(tester);
      for (final way in [w.cancel, w.createProject]) {
        final seen = [
          for (final key in control(way).evaluate())
            if (!key.flagsCollection.isHidden) placeOf(key),
        ];
        expect(seen, isNotEmpty, reason: '$way at $height');
        // What an edge cuts is lower than it is where all has room.
        final high = whole.putIfAbsent(way, () => seen.last.height);
        expect(seen.last.height, closeTo(high, .5), reason: '$way at $height');
      }
    }
  });
}

/// The stages of the tasks stand in one row on a phone, all in one size at every
/// size of text: where one has no room, all are smaller, not that one alone.
void checkOneSize(StudioTester studio) {
  for (final language in [StintLanguage.en, StintLanguage.ar]) {
    testWidgets(
      'the names in a row are one size at 200 % in ${language.name}',
      (tester) async {
        await studio.open(
          tester,
          'page=tasks&scale=2&lang=${language.name}',
          width: 402,
        );
        final w = StintWords(language);
        final heights = {
          for (final name in [
            for (final stage in Stage.values) w.taskStage(stage),
          ])
            name: tester.getRect(find.text(name).first).height,
        };
        final least = heights.values.reduce(math.min);
        expect(
          {
            for (final MapEntry(:key, :value) in heights.entries)
              if (value > least + .5) key: value,
          },
          isEmpty,
          reason: 'the smallest is $least high',
        );
      },
    );
  }
}

/// The report's table is never cut: where its words have no room, the report is
/// the list a phone has.
void checkHoursTable(StudioTester studio) {
  testWidgets("the report's table is never wider than its place", (
    tester,
  ) async {
    for (final language in ['en', 'ar']) {
      for (final width in [600.0, 720.0, 834.0, 1024.0, 1200.0, 1366.0]) {
        await studio.open(
          tester,
          'page=report&lang=$language',
          width: width,
          height: 1200,
        );
        final table = find.byType(Table);
        for (final scroll in tester.stateList<ScrollableState>(
          find.ancestor(of: table, matching: find.byType(Scrollable)),
        )) {
          if (scroll.position.axis == Axis.vertical) continue;
          expect(
            scroll.position.maxScrollExtent,
            0,
            reason: '$language at ${width.round()}',
          );
        }
      }
    }
    await studio.open(tester, 'page=report', width: 1440, height: 1200);
    expect(find.byType(Table), findsOne);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  testWidgets(
    "the report's table stands at 1024",
    (tester) async {
      await studio.open(tester, 'page=report', width: 1024, height: 1200);
      expect(find.byType(Table), findsOne);
    },
    variant: TargetPlatformVariant(const {
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );
}

/// The panels of the projects stand beside each other: the faces are beside the
/// due date in all of them, or under it in all.
void checkPanels(StudioTester studio) {
  for (final width in [834.0, 960.0, 1024.0, 1100.0, 1200.0, 1280.0, 1440.0]) {
    for (final language in StintLanguage.values) {
      testWidgets('the panels of the projects are set the same way at '
          '${width.round()} in ${language.name}', (tester) async {
        await studio.open(
          tester,
          'page=projects&lang=${language.name}',
          width: width,
        );
        final w = StintWords(language);
        final faces = [
          for (final face in drawn(w.mayaInitials).evaluate())
            tester.getRect(find.byElementPredicate((e) => e == face)),
        ];
        final ways = <String>{};
        for (final due
            in find
                .byWidgetPredicate(
                  (widget) =>
                      widget is RichText &&
                      widget.text.toPlainText().startsWith('${w.due} '),
                )
                .evaluate()) {
          final place = tester.getRect(
            find.byElementPredicate((e) => e == due),
          );
          // The face of the same panel: the nearest one.
          final face = faces.reduce(
            (a, b) =>
                (a.center - place.center).distance <
                    (b.center - place.center).distance
                ? a
                : b,
          );
          ways.add(face.center.dy < place.bottom ? 'beside' : 'under');
        }
        expect(ways, hasLength(1));
      });
    }
  }
}

/// Drop-downs under each other have one width, whatever each of them shows: those
/// of the settings, those of what an agent may do, and those of Tally's entries.
void checkPicks(StudioTester studio) {
  for (final width in [402.0, 1440.0]) {
    for (final language in StintLanguage.values) {
      testWidgets('drop-downs under each other have one width at '
          '${width.round()} in ${language.name}', (tester) async {
        final w = StintWords(language);
        Future<void> alike(
          String page,
          int least,
          Iterable<Pattern> labels,
        ) async {
          final widths = [
            for (final label in labels)
              for (final pick in control(label).evaluate()) placeOf(pick).width,
          ];
          expect(widths, hasLength(greaterThanOrEqualTo(least)), reason: page);
          expect(
            widths.reduce(math.max) - widths.reduce(math.min),
            lessThan(.5),
            reason: '$page: $widths',
          );
        }

        Future<void> open(String page) => studio.open(
          tester,
          'page=$page&lang=${language.name}',
          width: width,
        );

        for (final chosen in ['theme=day', 'theme=night&density=compact']) {
          await open('settings&$chosen');
          await alike('settings, $chosen', 3, [
            for (final name in [
              w.appearance,
              w.textSize,
              w.density,
              w.languageLabel,
            ])
              starting('$name: '),
          ]);
        }
        await open('chat&id=tally');
        await alike('the entries', 2, [
          for (final entry in looseEntries)
            starting(w.projectOf(w.text(entry.note))),
        ]);
        if (control(starting(w.aboutIt)).evaluate().isNotEmpty) {
          await press(tester, starting(w.aboutIt));
        }
        await alike('what Tally may do', 2, [
          for (final rule in Rule.values)
            RegExp(': ${RegExp.escape(w.rule(rule))}\$'),
        ]);
      });
    }
  }
}
