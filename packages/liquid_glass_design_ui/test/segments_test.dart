import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;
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
    bool tabs = false,
    Set<_Span> off = const {},
    List<String> words = const ['Day', 'Week', 'Month'],
    double? width = wide,
  }) => SizedBox(
    width: width,
    child: StatefulBuilder(
      builder: (context, set) => GlassSegmentedControl<_Span>(
        value: value,
        semanticLabel: 'Span',
        tabs: tabs,
        disabledChildren: off,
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

  // Tabs have the arrows along them; up and down stay the page's.
  for (final way in TextDirection.values) {
    testWidgets('as tabs, the keys along it choose, ${way.name}', (t) async {
      await t.pumpWidget(stage(one(tabs: true), way: way));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      final (on, back) = way == TextDirection.ltr
          ? (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft)
          : (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);
      for (final (key, to) in [
        (on, _Span.week),
        (LogicalKeyboardKey.arrowDown, _Span.week),
        (LogicalKeyboardKey.arrowUp, _Span.week),
        (on, _Span.month),
        (on, _Span.day),
        (back, _Span.month),
        (LogicalKeyboardKey.home, _Span.day),
        (LogicalKeyboardKey.end, _Span.month),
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

    testWidgets('as tabs, a screen reader hears three tabs, ${way.name}', (
      t,
    ) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(one(tabs: true), way: way));
      expect(
        t.getSemantics(find.bySemanticsLabel('Span')).role,
        SemanticsRole.tabBar,
      );
      void says(String chosen) {
        for (final word in ['Day', 'Week', 'Month']) {
          final node = t
              .getSemantics(find.bySemanticsLabel(word))
              .getSemanticsData();
          expect(
            (
              node.role,
              node.flagsCollection.isSelected,
              node.flagsCollection.isChecked,
            ),
            (
              SemanticsRole.tab,
              word == chosen ? Tristate.isTrue : Tristate.isFalse,
              CheckedState.none,
            ),
            reason: word,
          );
        }
      }

      says('Day');
      t.semantics.tap(find.semantics.byLabel('Week'));
      await t.pumpAndSettle();
      expect(value, _Span.week);
      says('Week');
      heard.dispose();
    });
  }

  for (final dark in [false, true]) {
    testWidgets('as tabs it looks the same${dark ? ', dark' : ''}', (t) async {
      await ready(t);
      Future<List<Seen>> looks({required bool tabs}) async {
        value = _Span.day;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          stage(
            one(tabs: tabs),
            brightness: dark ? Brightness.dark : Brightness.light,
          ),
        );
        await t.pumpAndSettle();
        final rest = await see(t), finger = await t.startGesture(at(t, 0));
        await t.pump(const Duration(milliseconds: 16));
        await t.pump(const Duration(milliseconds: 400));
        final held = await see(t);
        await finger.moveTo(at(t, 2));
        await t.pump(const Duration(milliseconds: 16));
        await finger.up();
        await t.pumpAndSettle();
        expect(value, _Span.month);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        return [rest, held, await see(t)];
      }

      final plain = await looks(tabs: false), tabs = await looks(tabs: true);
      for (final other in plain.skip(1)) {
        expect(other.changed(plain.first).isEmpty, isFalse);
      }
      for (final (i, state) in [
        'at rest',
        'held',
        'with the keyboard',
      ].indexed) {
        expect(tabs[i].rgba, plain[i].rgba, reason: state);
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

  // Apple's words keep their size and are cut (iOS 27.2); ours get smaller first, as long as they can be read.
  testWidgets('words of too many places are cut, not too small to read', (
    t,
  ) async {
    Widget months(double width, {double text = 1, int count = 8}) => stage(
      SizedBox(
        width: width,
        child: GlassSegmentedControl<int>(
          value: 0,
          onChanged: (_) {},
          children: {
            for (final (i, month) in const [
              'January',
              'February',
              'March',
              'April',
              'September',
              'October',
              'November',
              'December',
            ].take(count).indexed)
              i: Text(month),
          },
        ),
      ),
      text: text,
    );
    List<(double, bool)> drawn() => [
      for (final words in t.allRenderObjects.whereType<RenderParagraph>())
        (
          MatrixUtils.transformRect(
                words.getTransformTo(null),
                Offset.zero & words.size,
              ).height /
              words.size.height *
              words.textScaler.scale(words.text.style!.fontSize!),
          words.didExceedMaxLines,
        ),
    ];
    Finder track() => find.byType(LensPane);

    for (final text in [1.0, 1.5]) {
      await t.pumpWidget(months(354, text: text));
      for (final (size, _) in drawn()) {
        expect(size, closeTo(11, .01));
      }
      expect(drawn().where((words) => words.$2).length, greaterThan(8));
      final high = t.getSize(track()).height;
      expect(high, 32, reason: 'They take one line.');
      // Laid out again, as when the window turns, they are the same.
      await t.pumpWidget(months(356, text: text));
      await t.pumpWidget(months(354, text: text));
      expect(t.getSize(track()).height, high);
    }
    for (final month in ['January', 'September']) {
      expect(find.bySemanticsLabel(month), findsOne);
    }
    expect(t.takeException(), isNull);

    // With more room they are whole again, and of their own size.
    await t.pumpWidget(months(420, count: 3));
    expect(drawn().toSet(), {(13.0, false)});
    // In between they only get smaller.
    await t.pumpWidget(months(340, count: 3));
    expect(drawn().every((words) => words.$1 > 11 && !words.$2), isTrue);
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
                18),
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

    // The longest one's eight letters, an em wide each in the test font, and 9 beside them.
    final own = await wide((it) => Center(child: it));
    expect(own, inInclusiveRange(3 * (8 * 13 + 18.0), 3 * (8 * 13 + 19.0)));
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

  // As SwiftUI's segmented picker: every place 14 wider on both sides than the widest words (three of 74.5 for a word of 46.5).
  testWidgets("on a Mac's page every place has room for the widest words", (
    t,
  ) async {
    for (final tabs in [false, true]) {
      await t.pumpWidget(
        stage(
          GlassSizes.desktop(
            child: one(
              width: null,
              tabs: tabs,
              words: const ['Day', 'Weeks', 'All year'],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final row = t.getRect(find.byType(LensPane));
      // Letters of 13 by 13 in the test font.
      if (!tabs) expect(row.size, const Size(3 * (8 * 13 + 28), 28));
      for (final (i, word) in ['Day', 'Weeks', 'All year'].indexed) {
        expect(
          t.getCenter(find.text(word).first).dx,
          closeTo(row.left + row.width / 3 * (i + .5), .5),
          reason: '$word, tabs: $tabs',
        );
      }
    }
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
    'on a desktop as on an iPad a pointer marks no place, not the chosen one either, and the words keep their size',
    (t) async {
      await ready(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        await mouse.moveTo(Offset.zero);
        await t.pumpWidget(
          stage(
            RawPlatformScope(platform: platform, child: one()),
            color: const Color(0xFFFFFFFF),
            size: const Size(1024, 768),
          ),
        );
        await t.pumpAndSettle();
        final rest = await see(t);
        for (var i = 0; i < 3; i++) {
          await mouse.moveTo(at(t, i));
          final first = await see(t);
          await t.pumpAndSettle();
          expect(
            (first.changed(rest, by: 0), (await see(t)).changed(rest, by: 0)),
            (Rect.zero, Rect.zero),
            reason: '${platform.name}, place $i',
          );
        }
      }
    },
  );

  // A count beside a name may go as that one is chosen, and the row gets narrower with it.
  for (final way in TextDirection.values) {
    for (final tapped in [true, false]) {
      testWidgets(
        'the lens slides to a segment whose words change as it is chosen, ${way.name}, by ${tapped ? 'a tap' : 'the app'}',
        (t) async {
          var open = 0;
          late StateSetter set;
          await t.pumpWidget(
            stage(
              StatefulBuilder(
                builder: (context, setter) {
                  set = setter;
                  return GlassSegmentedControl<int>(
                    value: open,
                    onChanged: (i) => setter(() => open = i),
                    children: {
                      0: const Text('Details'),
                      1: Text(open == 1 ? 'Comments' : 'Comments (12)'),
                    },
                  );
                },
              ),
              way: way,
            ),
          );
          final row = find.byType(GlassSegmentedControl<int>);
          // The middle of the lens as a share of the row, which gets narrower and wider.
          double share() => lens(t) / t.getSize(find.byType(LensPane)).width;
          for (final to in [1, 0]) {
            final from = share(), wide = t.getSize(row).width;
            if (tapped) {
              await t.tapAt(
                t.getRect(row).centerLeft +
                    Offset(wide * (way == TextDirection.ltr ? to : 1 - to), 0) +
                    Offset(
                      to == (way == TextDirection.ltr ? 0 : 1) ? 20 : -20,
                      0,
                    ),
              );
            } else {
              set(() => open = to);
            }
            final seen = [from];
            for (var i = 0; i < 40; i++) {
              await t.pump(const Duration(milliseconds: 16));
              seen.add(share());
            }
            await t.pumpAndSettle();
            expect(open, to);
            expect(t.getSize(row).width, isNot(wide));
            expect((share() - from).abs(), greaterThan(.4));
            for (var i = 1; i < seen.length; i++) {
              expect(
                (seen[i] - seen[i - 1]).abs(),
                lessThan(.2),
                reason: '$seen',
              );
            }
          }
        },
      );
    }
  }

  group('one that is off', () {
    for (final tabs in [false, true]) {
      final as = tabs ? 'as tabs' : 'as a value';
      testWidgets('is chosen by no tap, no slide and no key, $as', (t) async {
        await t.pumpWidget(stage(one(tabs: tabs, off: const {_Span.week})));
        await t.tapAt(at(t, 1));
        await t.pumpAndSettle();
        final from = t.getCenter(find.text('Day').first);
        for (final (to, then) in [
          (at(t, 1), const <_Span>[]),
          (at(t, 2), const [_Span.month]),
        ]) {
          final finger = await t.startGesture(from);
          await t.pump(const Duration(milliseconds: 400));
          for (var i = 1; i <= 20; i++) {
            await finger.moveTo(Offset.lerp(from, to, i / 20)!);
            await t.pump(const Duration(milliseconds: 16));
          }
          await finger.up();
          await t.pumpAndSettle();
          expect(told, then);
        }
        value = _Span.day;
        told.clear();
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(stage(one(tabs: tabs, off: const {_Span.week})));
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pumpAndSettle();
        expect(told, [_Span.month]);
      });
    }

    testWidgets('is grey, and a screen reader hears that it is off', (t) async {
      final reader = t.ensureSemantics();
      await t.pumpWidget(stage(one(off: const {_Span.week})));
      expect(
        t.getSemantics(find.bySemanticsLabel('Week')),
        isSemantics(isEnabled: false, hasTapAction: false),
      );
      expect(
        t.getSemantics(find.bySemanticsLabel('Month')),
        isSemantics(isEnabled: true, hasTapAction: true),
      );
      double strength(String word) => t
          .widgetList<Strength>(
            find.ancestor(
              of: find.text(word).first,
              matching: find.byType(Strength),
            ),
          )
          .fold(1, (all, it) => all * it.strength);
      expect(strength('Week'), .25);
      expect(strength('Month'), 1);
      reader.dispose();
    });

    testWidgets('can still be the chosen one', (t) async {
      value = _Span.week;
      await t.pumpWidget(stage(one(off: const {_Span.week})));
      await t.tapAt(at(t, 1));
      await t.pumpAndSettle();
      expect(told, isEmpty);
      await t.tapAt(at(t, 0));
      await t.pumpAndSettle();
      expect(told, [_Span.day]);
    });
  });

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

  testWidgets('a button without any room has its words as if there were', (
    t,
  ) async {
    await t.pumpWidget(
      GlassApp(
        home: Center(
          child: SizedBox(
            width: 16,
            child: GlassButton(onPressed: () {}, child: const Text('Save')),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(t.getSize(find.byType(GlassButton)).width, 16);
  });
}
