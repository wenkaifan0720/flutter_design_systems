import 'dart:ui' show CheckedState;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope, RawSegmentedButton;
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;
import 'package:liquid_glass_design_ui/src/whole.dart' show RenderWholeWords;

import 'scene.dart';

enum _Span { day, week, month }

// What a segmented control does beside its motion, which choice_test looks at.
void main() {
  SceneBinding.instance;
  const wide = 330.0;
  final it = find.byType(GlassSegmentedControl<_Span>);
  late _Span value;
  late List<_Span> told;
  setUp(() {
    value = _Span.day;
    told = [];
  });

  Widget one({
    bool enabled = true,
    bool obeys = true,
    List<String> words = const ['Day', 'Week', 'Month'],
    double? width = wide,
  }) => SizedBox(
    width: width,
    child: StatefulBuilder(
      builder: (context, set) => GlassSegmentedControl<_Span>(
        value: value,
        semanticLabel: 'Span',
        onChanged: !enabled
            ? null
            : (v) {
                told.add(v);
                if (obeys) set(() => value = v);
              },
        children: {
          for (final span in _Span.values) span: Text(words[span.index]),
        },
      ),
    ),
  );
  double lens(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane)).motion.middle;
  // The middle of a place, from the left.
  Offset at(WidgetTester t, int i) =>
      t.getRect(it).centerLeft + Offset(wide / 3 * (i + .5), 0);

  for (final way in TextDirection.values) {
    testWidgets('the keys choose, ${way.name}', (t) async {
      await t.pumpWidget(stage(one(), way: way));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      for (final (key, to) in [
        (
          way == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
          _Span.week,
        ),
        (LogicalKeyboardKey.arrowDown, _Span.month),
        (LogicalKeyboardKey.arrowDown, _Span.day),
        (LogicalKeyboardKey.end, _Span.month),
        (LogicalKeyboardKey.arrowUp, _Span.week),
        (LogicalKeyboardKey.home, _Span.day),
      ]) {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
        expect(value, to, reason: '${key.debugName} $told');
        expect(
          lens(t),
          closeTo(
            wide /
                3 *
                ((way == TextDirection.ltr ? to.index : 2 - to.index) + .5),
            .1,
          ),
        );
      }
    });
  }

  testWidgets('a screen reader hears one question with three answers', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(one()));
    expect(
      t.getSemantics(find.bySemanticsLabel('Span')).role,
      SemanticsRole.radioGroup,
    );
    for (final (word, state) in [
      ('Day', CheckedState.isTrue),
      ('Week', CheckedState.isFalse),
      ('Month', CheckedState.isFalse),
    ]) {
      final node = t
          .getSemantics(find.bySemanticsLabel(word))
          .getSemanticsData();
      expect(
        (
          node.flagsCollection.isChecked,
          node.flagsCollection.isInMutuallyExclusiveGroup,
        ),
        (state, true),
        reason: word,
      );
    }
    t.semantics.tap(find.semantics.byLabel('Week'));
    await t.pumpAndSettle();
    expect(value, _Span.week);
    heard.dispose();
  });

  testWidgets('the lens goes back if the app leaves the value as it is', (
    t,
  ) async {
    await t.pumpWidget(stage(one(obeys: false)));
    final rest = lens(t);
    await t.tapAt(at(t, 2));
    await t.pumpAndSettle();
    expect(told, [_Span.month]);
    expect(lens(t), closeTo(rest, .1));
  });

  testWidgets('a finger finds the place it is over 40 points high', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await t.pumpWidget(stage(one()));
    expect(t.getSize(it), const Size(wide, 40));
    expect(t.getSize(find.byType(LensPane)), const Size(wide, 32));
    for (final (i, dy) in [(2, -19.5), (0, 19.5), (1, -18.0)]) {
      await t.tapAt(at(t, i) + Offset(0, dy));
      await t.pumpAndSettle();
      expect(value.index, i);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('larger words make it higher, stay whole and of one size', (
    t,
  ) async {
    List<RenderWholeWords> words() =>
        t.allRenderObjects.whereType<RenderWholeWords>().toList();
    double sizeOf(RenderWholeWords w) =>
        MatrixUtils.transformRect(
          w.child!.getTransformTo(null),
          Offset.zero & w.child!.size,
        ).width /
        w.child!.size.width;
    const long = ['Every photo', 'New', 'None'];
    await t.pumpWidget(stage(one(words: long)));
    expect(t.getSize(find.byType(LensPane)).height, 2 * 13 + 12);
    expect(words().map(sizeOf).toSet(), {1.0});
    await t.pumpWidget(stage(one(words: long), text: 2));
    await t.pump();
    // 'Every' has no room now.
    final sizes = words().map(sizeOf).toList();
    expect(sizes.length, 6);
    for (final size in sizes) {
      expect(
        size,
        allOf(closeTo(sizes.first, 1e-9), lessThan(1), greaterThan(.3)),
      );
    }
    final track = t.getRect(find.byType(LensPane));
    for (final (i, part) in words().indexed) {
      final box = MatrixUtils.transformRect(
            part.child!.getTransformTo(null),
            Offset.zero & part.child!.size,
          ),
          place = track.left + wide / 3 * (i % 3);
      expect(box.left, greaterThanOrEqualTo(place + 7.9));
      expect(box.right, lessThanOrEqualTo(place + wide / 3 - 7.9));
      expect(box.top, greaterThanOrEqualTo(track.top + 5.9));
      expect(box.bottom, lessThanOrEqualTo(track.bottom - 5.9));
    }
    // And back.
    await t.pumpWidget(stage(one()));
    await t.pump();
    expect(t.getSize(find.byType(LensPane)).height, 32);
    expect(words().map(sizeOf).toSet(), {1.0});
  });

  testWidgets('in a row it is as wide as its widest word asks for', (t) async {
    await t.pumpWidget(
      stage(Row(mainAxisSize: MainAxisSize.min, children: [one(width: null)])),
    );
    final words = t.allRenderObjects.whereType<RenderWholeWords>();
    expect(
      t.getSize(it).width,
      closeTo(
        3 *
            (words.map((w) => w.size.width).reduce((a, b) => a > b ? a : b) +
                16),
        .1,
      ),
    );
  });

  testWidgets('it is as wide as its words want, or as its parent makes it', (
    t,
  ) async {
    const words = ['Day', 'Week', 'All year'];
    Future<double> wide(Widget Function(Widget) around) async {
      await t.pumpWidget(stage(around(one(width: null, words: words))));
      return t.getSize(it).width;
    }

    // The longest one's eight letters, an em wide each in the test font, and 8 beside them.
    final own = await wide((it) => Center(child: it));
    expect(own, inInclusiveRange(3 * (8 * 13 + 16.0), 3 * (8 * 13 + 17.0)));
    // At that width its words are as large as anywhere.
    for (final w in t.allRenderObjects.whereType<RenderWholeWords>()) {
      expect(w.child!.getTransformTo(w).getMaxScaleOnAxis(), 1);
    }
    expect(await wide((it) => Column(children: [it])), own);
    expect(await wide((it) => IntrinsicWidth(child: it)), own);
    // Less where there is less room.
    expect(
      await wide(
        (it) => Center(
          child: SizedBox(width: 300, child: Center(child: it)),
        ),
      ),
      300,
    );
    // And as wide as a parent that gives it a width makes it.
    expect(
      await wide(
        (it) => SizedBox(
          width: 420,
          child: Row(children: [Expanded(child: it)]),
        ),
      ),
      420,
    );
    expect(await wide((it) => SizedBox(width: 420, child: it)), 420);
  });

  testWidgets('disabled, it is seen at half its strength and no key moves it', (
    t,
  ) async {
    await ready(t);
    Future<(int, int)> tones({required bool enabled}) async {
      await t.pumpWidget(
        stage(one(enabled: enabled), color: const Color(0xFFFF0000)),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      return (
        seen.colour(at(t, 0) + const Offset(-40, 0))[1],
        seen.colour(at(t, 2) + const Offset(45, 0))[1],
      );
    }

    final (knob, trough) = await tones(enabled: true);
    final (faintKnob, faintTrough) = await tones(enabled: false);
    expect(knob, 255);
    expect(faintKnob, closeTo(knob / 2, 1));
    expect(faintTrough, closeTo(trough / 2, 1));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(told, isEmpty);
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets(
    'on a desktop a pointer marks its place with a capsule as large as the chosen mark, at once, and over the chosen place its mark darkens; on an iPad nothing marks a place',
    (t) async {
      await ready(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        final desk = platform == TargetPlatform.macOS;
        await mouse.moveTo(Offset.zero);
        await t.pumpWidget(
          stage(
            RawPlatformScope(platform: platform, child: one()),
            color: const Color(0xFFFFFFFF),
            size: const Size(1024, 768),
          ),
        );
        await t.pumpAndSettle();
        // The words a pointer reaches: not those the lens shows.
        final week = find
            .descendant(
              of: find.byType(RawSegmentedButton<int>),
              matching: find.text('Week'),
            )
            .first;
        final rest = await see(t),
            words = t.getRect(week),
            side = at(t, 1) - const Offset(wide / 6 - 8, 0);
        await mouse.moveTo(at(t, 1));
        final first = await see(t);
        await t.pumpAndSettle();
        final over = await see(t);
        expect(
          t.getRect(week).width,
          moreOrLessEquals(words.width, epsilon: .2),
          reason: '$platform: the words keep their size',
        );
        if (!desk) {
          expect(
            (first.changed(rest, by: 0), over.changed(rest, by: 0)),
            (Rect.zero, Rect.zero),
            reason: 'an iPad marks no place',
          );
          await mouse.moveTo(at(t, 0));
          await t.pumpAndSettle();
          expect(
            (await see(t)).changed(rest, by: 0),
            Rect.zero,
            reason: 'nor the chosen one',
          );
          continue;
        }
        expect(
          over.changed(rest, by: 2),
          rectMoreOrLessEquals(
            Rect.fromCenter(center: at(t, 1), width: wide / 3 - 4, height: 28),
            epsilon: 1.1,
          ),
        );
        expect(rest.at(side) - over.at(side), inInclusiveRange(5, 14));
        expect(first.at(side), over.at(side), reason: 'at once');
        // Over the chosen place all of its mark darkens by 8.5 %, at once.
        await mouse.moveTo(at(t, 0));
        final chosenFirst = await see(t);
        await t.pumpAndSettle();
        final chosen = await see(t),
            mark = at(t, 0) - const Offset(wide / 6 - 8, 0);
        await mouse.moveTo(Offset.zero);
        await t.pumpAndSettle();
        final back = await see(t);
        expect(
          chosen.changed(back, by: 2),
          rectMoreOrLessEquals(
            Rect.fromCenter(center: at(t, 0), width: wide / 3 - 4, height: 28),
            epsilon: 1.1,
          ),
        );
        expect(back.at(mark) - chosen.at(mark), inInclusiveRange(18, 25));
        expect(chosenFirst.at(mark), chosen.at(mark), reason: 'at once');
      }
    },
  );

  testWidgets('the keyboard shows a ring around all of it', (t) async {
    await ready(t);
    await t.pumpWidget(stage(one(), color: const Color(0xFFC0C0C0)));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    final ring = await see(t), box = t.getRect(find.byType(LensPane));
    for (final p in [
      box.topCenter + const Offset(0, .5),
      box.bottomCenter - const Offset(0, .5),
      box.centerLeft + const Offset(.5, 0),
      box.centerRight - const Offset(.5, 0),
    ]) {
      expect(ring.colour(p), [0, 136, 255]);
    }
    await t.tapAt(at(t, 1));
    await t.pumpAndSettle();
    expect(
      (await see(t)).colour(box.topCenter + const Offset(0, .5))[2],
      lessThan(220),
      reason: 'a finger shows none',
    );
  });
}
