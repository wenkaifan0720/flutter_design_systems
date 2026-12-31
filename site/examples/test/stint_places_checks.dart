// Each place is a page of its own: one finds it as far down as it was left, from
// its first frame, and the bar says it is the one that is open. A press on the tab
// one is on leads to its top.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Tristate;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import '../../study/stint_core/test/support/shares.dart';
import 'looks.dart';

const _w = StintWords();

const _phone = Size(402, 874), _tablet = Size(834, 1112);
const _desktop = Size(1440, 900);

/// From each place to each other one, in one walk from Today back to Today.
final _walk = [
  for (var step = 1; step < Place.tabs.length; step++)
    for (var i = 1; i <= Place.tabs.length; i++)
      Place.tabs[i * step % Place.tabs.length],
];

/// The lists the page scrolls in, from top to bottom.
List<ScrollPosition> _lists(WidgetTester tester) => tester
    .stateList<ScrollableState>(
      find.descendant(
        of: find.byType(PageTurn),
        matching: find.byType(Scrollable),
        skipOffstage: false,
      ),
    )
    .where((list) => list.widget.axisDirection == AxisDirection.down)
    // A field's words scroll too.
    .where(
      (list) =>
          list.context.findAncestorWidgetOfExactType<EditableText>() == null,
    )
    .map((list) => list.position)
    .where((at) => at.hasContentDimensions)
    .toList();

/// How far down each of them is.
List<int> _stands(WidgetTester tester) => [
  for (final list in _lists(tester)) list.pixels.round(),
];

/// What the app's bar or its side list has for each place.
Map<Place, SemanticsNode> _tabs({required bool chosen}) => {
  for (final node in find.semantics.byPredicate((_) => true).evaluate())
    if (node.getSemanticsData() case final data
        when (data.flagsCollection.isSelected == Tristate.isTrue) == chosen &&
            data.flagsCollection.isSelected != Tristate.none)
      for (final place in Place.tabs)
        if (RegExp(
          '^${RegExp.escape(_w.nameOf(place))}\\b',
          caseSensitive: false,
        ).hasMatch(data.label))
          place: node,
};

Offset _middleOf(SemanticsNode node) {
  var rect = node.rect;
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    if (at.transform case final transform?) {
      rect = MatrixUtils.transformRect(transform, rect);
    }
  }
  return rect.center;
}

Future<StudioHost> _open(
  WidgetTester tester,
  String look,
  Size size, {
  StintLaunch launch = const StintLaunch(),
  bool still = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (still) {
    // An iPhone's setting is one of its own.
    final phone = size.width < 600;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(
          disableAnimations: !phone,
          reduceMotion: phone,
        );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  final app = await tester.runAsync(() => studies.openStudy(look, launch));
  await tester.pumpWidget(app!);
  await _rest(tester);
  return tester
      .widget<StudioScope>(find.byType(StudioScope).first)
      .host
      .currentState!;
}

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// The pixels of the page's first 130 rows.
Future<Uint8List> _top(WidgetTester tester) async {
  final page = tester.renderObject<RenderBox>(find.byType(PageTurn).last);
  final at = page.localToGlobal(Offset.zero);
  final view = tester.binding.renderViews.single;
  return (await tester.runAsync(() async {
    final image = await (view.debugLayer! as OffsetLayer).toImage(
      Rect.fromLTWH(at.dx, 0, page.size.width, 130),
    );
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;
}

Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// Scrolls the page's lists down, as far as they go, but at most by [by].
Future<List<int>> _scroll(WidgetTester tester, {double by = 300}) async {
  for (final list in _lists(tester)) {
    list.jumpTo(math.min(by, list.maxScrollExtent));
  }
  await _rest(tester);
  return _stands(tester);
}

void main() {
  if (looks.contains('material')) {
    testWidgets('what names the week or the timer leads to it', (tester) async {
      final host = await _open(tester, 'material', _phone);
      await host.go(Place.time);
      host.c
        ..shiftWeek(-1)
        ..showTime(TimeView.report);
      await _rest(tester);
      expect(await _scroll(tester), contains(greaterThan(0)));
      await host.go(Place.today);
      await _rest(tester);
      expect(await _scroll(tester), contains(greaterThan(0)));
      await host.showThisWeek();
      await tester.pump();
      expect(host.c.week, mondayOf(studyToday));
      expect(host.c.timeView, TimeView.timesheet);
      expect(_stands(tester).last, 0);
      await _rest(tester);
      await host.showTimer();
      await tester.pump();
      expect(_stands(tester).last, 0);
      await _close(tester);
    });
  }

  for (final look in looks) {
    for (final (i, (device, size, launch)) in [
      ('phone', _phone, const StintLaunch()),
      ('tablet', _tablet, const StintLaunch(arrangement: Arrangement.list)),
      ('desktop', _desktop, const StintLaunch(arrangement: Arrangement.list)),
      ('desktop with the board', _desktop, const StintLaunch()),
    ].indexed) {
      // A phone's bar in all of them, a side list in one of three windows.
      if (i > 0 && !triesAll(look) && turnOf(look) % 3 != i - 1) continue;
      testWidgets('$look, $device: each place stands where it was left', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final host = await _open(tester, look, size, launch: launch);
        final left = <Place, List<int>>{};
        var from = Place.today, moved = 0;
        for (final place in _walk) {
          left[from] = await _scroll(tester);
          moved += left[from]!.fold(0, math.max);
          await host.go(place);
          await tester.pump();
          final way = '${from.name} to ${place.name}';
          final first = _stands(tester);
          await _rest(tester);
          // Where the chats stand beside the page, the place itself is a talk.
          if (place != Place.chats || device == 'phone') {
            // The studio went on meanwhile: a page may have got shorter.
            final was = left[place];
            expect(
              _stands(tester),
              was == null
                  ? everyElement(0)
                  : [
                      for (final (i, list) in _lists(tester).indexed)
                        math.min(was[i], list.maxScrollExtent.round()),
                    ],
              reason: '$way: as far down as it was left',
            );
            expect(
              first,
              _stands(tester),
              reason: '$way: from the first frame',
            );
          }
          expect(
            _tabs(chosen: true).keys.toSet(),
            // A side list marks the open project or chat in place of theirs.
            device != 'phone' &&
                    const {Place.projects, Place.chats}.contains(place)
                ? anyOf(isEmpty, {place})
                : {place},
            reason: '$way: the open place',
          );
          from = place;
        }
        expect(moved, greaterThan(0), reason: 'something is scrolled');
        semantics.dispose();
        await _close(tester);
      });
    }

    for (final (i, (device, size)) in [
      ('phone', _phone),
      ('desktop', _desktop),
    ].indexed) {
      if (half(look, i, 0)) {
        testWidgets(
          '$look, $device: the bar of a page that was left scrolled is '
          'there from the first frame',
          (tester) async {
            // Without the turn of the page, whose pictures lie over each other.
            final host = await _open(tester, look, size, still: true);
            await _scroll(tester);
            // What a look paints with may take a moment to load.
            for (var i = 0; i < 40; i++) {
              final was = await _top(tester);
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 25)),
              );
              await tester.pump(const Duration(milliseconds: 50));
              if (i > 2 && listEquals(was, await _top(tester))) break;
            }
            await host.go(Place.projects);
            await _rest(tester);
            await host.go(Place.today);
            await tester.pump();
            final first = await _top(tester);
            for (var i = 0; i < 10; i++) {
              await tester.pump(const Duration(milliseconds: 50));
            }
            final last = await _top(tester);
            var other = 0;
            for (var i = 0; i < first.length; i += 4) {
              for (var c = 0; c < 3; c++) {
                if ((first[i + c] - last[i + c]).abs() > 24) {
                  other++;
                  break;
                }
              }
            }
            expect(
              other,
              0,
              reason: 'pixels that change after the first frame',
            );
            expect(_stands(tester), contains(greaterThan(0)));
            await host.go(Place.today);
            await tester.pump();
            expect(
              _stands(tester),
              everyElement(0),
              reason: 'at its top at once, without motion',
            );
            await _close(tester);
          },
        );
      }
      if (!half(look, i, 1)) continue;

      testWidgets('$look, $device: the tab one is on leads to the top', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await _open(tester, look, size);
        final far = await _scroll(tester);
        expect(far, contains(greaterThan(0)));
        // Liquid Glass's bar got small as the page went down: it has only the open
        // place then, and comes back first, as Apple's does.
        for (var i = 0; i < 2; i++) {
          final tab =
              _tabs(chosen: true)[Place.today] ??
              find.semantics.byLabel(_w.today).evaluate().lastOrNull;
          expect(tab, isNotNull, reason: 'Today is in the bar');
          await tester.tapAt(_middleOf(tab!));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 60));
          if (_stands(tester).reduce(math.max) < far.reduce(math.max)) break;
          await _rest(tester);
        }
        expect(
          _stands(tester).reduce(math.max),
          inExclusiveRange(0, far.reduce(math.max)),
          reason: 'it moves there',
        );
        await _rest(tester);
        expect(_stands(tester), everyElement(0));
        semantics.dispose();
        await _close(tester);
      });
    }

    testWidgets('$look: what is opened begins at its top and leads back', (
      tester,
    ) async {
      final host = await _open(tester, look, _phone);
      await host.go(Place.tasks);
      await _rest(tester);
      final tasks = await _scroll(tester);
      await host.go(Place.today);
      await _rest(tester);
      final today = await _scroll(tester);
      await host.open(host.c.openTasks.first);
      await _rest(tester);
      expect(
        _stands(tester).last,
        0,
        reason: 'the task, and not where Tasks was left',
      );
      host.leaveTask();
      await _rest(tester);
      if (host.c.place != Place.today) await host.go(Place.today);
      await _rest(tester);
      expect(_stands(tester), today);
      await host.go(Place.tasks);
      await tester.pump();
      expect(_stands(tester), tasks);
      await _close(tester);
    });

    testWidgets('$look: a list that got shorter stands at its end', (
      tester,
    ) async {
      final host = await _open(tester, look, _phone);
      for (final place in [Place.tasks, Place.projects]) {
        await host.go(place);
        await _rest(tester);
        await _scroll(tester, by: 1e6);
        final was = _lists(tester).last.maxScrollExtent;
        await host.go(Place.today);
        await _rest(tester);
        if (place == Place.tasks) {
          host.c.changeTasks({
            for (final task in host.crew.inStage(host.stage).skip(6)) task.id,
          }, done: true);
        } else {
          for (final project in host.c.projects.skip(2).toList()) {
            host.c.removeProject(project.id);
          }
        }
        await host.go(place);
        await tester.pump();
        final list = _lists(tester).last, end = list.maxScrollExtent;
        // A few cards may have room without scrolling.
        if (was > 0) {
          expect(end, lessThan(was), reason: '${place.name} is shorter');
        }
        for (var i = 0; i < 8; i++) {
          expect(list.pixels, closeTo(end, .5), reason: 'frame $i');
          await tester.pump(const Duration(milliseconds: 32));
        }
      }
      await _close(tester);
    });

    testWidgets('$look: another width and other words keep the place', (
      tester,
    ) async {
      final host = await _open(tester, look, _phone);
      final far = (await _scroll(tester, by: 200)).reduce(math.max);
      expect(far, 200);
      final settings = host.c.settings;
      for (final (what, change) in <(String, VoidCallback)>[
        ('in the dark', () => settings.appearance = Appearance.dark),
        ('in Spanish', () => settings.language = StintLanguage.es),
        ('from right to left', () => settings.language = StintLanguage.ar),
        ('in large type', () => settings.scale = 1.3),
      ]) {
        settings.update(change);
        await _rest(tester);
        expect(_stands(tester), contains(far), reason: what);
      }
      for (final size in [const Size(640, 874), _phone]) {
        tester.view.physicalSize = size;
        await _rest(tester);
        expect(_stands(tester), contains(far), reason: '${size.width} wide');
      }
      await _close(tester);
    });
  }
}
