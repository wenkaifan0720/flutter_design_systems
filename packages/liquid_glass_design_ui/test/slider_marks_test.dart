import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart'
    show LensMotion, LensPlaces;
import 'package:ui_core/ui_core.dart' show RawHaptics, RawHapticsScope;

import 'scene.dart';

// Where a slider's knob rests and how it goes there: steps, marks and marks with names, a neutral value, no knob. Measured on Apple's (doc/provenance.md).
void main() {
  SceneBinding.instance;
  const wide = 320.0, way = wide - 37;
  const plain = [
    GlassSliderTick(0),
    GlassSliderTick(.2),
    GlassSliderTick(.4),
    GlassSliderTick(.6),
    GlassSliderTick(.8),
    GlassSliderTick(1),
  ];
  const named = [
    GlassSliderTick(0, label: 'Low'),
    GlassSliderTick(.5, label: 'Middle'),
    GlassSliderTick(1, label: 'High'),
  ];
  final it = find.byType(GlassSlider);
  late double value;
  late List<double> told;
  late int felt;
  setUp(() {
    value = .4;
    told = [];
    felt = 0;
  });

  Widget one({
    double min = 0,
    double max = 1,
    double? step,
    List<GlassSliderTick>? ticks,
    double? neutral,
    bool knob = true,
    bool enabled = true,
    double width = wide,
    String Function(double value)? says,
  }) => RawHapticsScope(
    haptics: RawHaptics(selectionChanged: () => felt++),
    child: SizedBox(
      width: width,
      child: StatefulBuilder(
        builder: (context, set) => GlassSlider(
          value: value,
          min: min,
          max: max,
          step: step,
          ticks: ticks,
          neutralValue: neutral,
          showThumb: knob,
          semanticLabel: 'Volume',
          semanticFormatterCallback: says,
          onChanged: !enabled
              ? null
              : (v) => set(() {
                  value = v;
                  told.add(v);
                }),
        ),
      ),
    ),
  );

  LensMotion motion(WidgetTester t) =>
      t.widget<LensPlaces>(find.byType(LensPlaces)).motion;
  double left(WidgetTester t) => t.getTopLeft(find.byType(LensPlaces)).dx;
  // The share of its way the knob is at.
  double share(WidgetTester t) => (motion(t).middle - 37 / 2) / way;
  Offset on(WidgetTester t, double share) =>
      Offset(left(t) + 37 / 2 + share * way, t.getCenter(it).dy);
  // Two, as the first after a rest only starts the clock.
  Future<void> frame(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
  }

  // Pulls the knob by so many points, without the ten before it moves.
  Future<TestGesture> pull(WidgetTester t, double from, double by) async {
    final finger = await t.startGesture(on(t, from));
    await finger.moveBy(Offset(10 * by.sign, 0));
    await finger.moveBy(Offset(by, 0));
    await frame(t);
    return finger;
  }

  // Lets go after a rest, so that nothing is thrown.
  Future<void> leave(WidgetTester t, TestGesture finger) async {
    await finger.moveBy(Offset.zero, timeStamp: const Duration(seconds: 1));
    await finger.up(timeStamp: const Duration(seconds: 1));
    await t.pumpAndSettle();
  }

  testWidgets('a knob of steps goes from one to the next under a finger', (
    t,
  ) async {
    value = 2;
    await t.pumpWidget(stage(one(max: 5, step: 1)));
    final finger = await pull(t, .4, 25);
    expect(value, 2);
    expect(share(t), closeTo(.4, .01));
    for (var i = 0; i < 12; i++) {
      await finger.moveBy(const Offset(10, 0));
      await frame(t);
      expect(share(t), closeTo(value / 5, .01), reason: 'it rests on steps');
    }
    expect(told, [3, 4]);
    await leave(t, finger);
    expect(share(t), closeTo(.8, 1e-3));
    // Thrown, it goes on to a step.
    await t.fling(it, const Offset(1, 0), 1);
    await t.flingFrom(on(t, .8), const Offset(-60, 0), 1500);
    await t.pumpAndSettle();
    expect(value, value.roundToDouble());
    expect(share(t), closeTo(value / 5, 1e-3));
  });

  testWidgets(
    'steps that don\'t fit end at the last one, at the end of the line',
    (t) async {
      value = 3;
      await t.pumpWidget(stage(one(max: 10, step: 3)));
      expect(share(t), closeTo(1 / 3, 1e-3));
      final finger = await pull(t, 1 / 3, 400);
      expect(value, 9);
      await leave(t, finger);
      expect(share(t), closeTo(1, 1e-3));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      for (final (key, to) in [
        (LogicalKeyboardKey.arrowRight, 9),
        (LogicalKeyboardKey.arrowLeft, 6),
        (LogicalKeyboardKey.home, 0),
        (LogicalKeyboardKey.pageUp, 3),
        (LogicalKeyboardKey.end, 9),
      ]) {
        await t.sendKeyEvent(key);
        await t.pump();
        expect(value, to, reason: key.debugName);
      }
    },
  );

  testWidgets('steps that aren\'t whole numbers stay exact', (t) async {
    value = .1;
    await t.pumpWidget(stage(one(step: .1)));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    for (var i = 2; i <= 10; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(value, closeTo(i / 10, 1e-9));
    }
    expect(told.length, 9);
  });

  testWidgets('marks are the only places, and draw the knob to them', (
    t,
  ) async {
    await t.pumpWidget(stage(one(ticks: plain)));
    final finger = await pull(t, .4, .04 * wide);
    // An S between two marks, as steep at any distance: a fifth of the way on, it has hardly left.
    expect(share(t), closeTo(.4 + .2 / 122.5, .004));
    expect(value, .4);
    await finger.moveBy(const Offset(.06 * wide, 0));
    await frame(t);
    expect(share(t), closeTo(.5, .01), reason: 'half way');
    await finger.moveBy(const Offset(.02 * wide, 0));
    await frame(t);
    expect((value, felt), (.6, 1));
    expect(share(t), greaterThan(.55));
    await leave(t, finger);
    expect(share(t), closeTo(.6, 1e-3));
    expect(told, [.6], reason: 'nothing between two marks is told');
  });

  testWidgets(
    'past the last mark the knob goes with the finger, and comes back',
    (t) async {
      const inner = [
        GlassSliderTick(.2),
        GlassSliderTick(.5),
        GlassSliderTick(.7),
      ];
      value = .5;
      await t.pumpWidget(stage(one(ticks: inner)));
      final finger = await pull(t, .5, .4 * wide);
      expect(value, .7);
      expect(share(t), closeTo(.9, .01));
      await leave(t, finger);
      expect(value, .7);
      expect(share(t), closeTo(.7, 1e-3));
      // A value that is on no mark shows at the nearest.
      value = .3;
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(stage(one(ticks: inner)));
      expect(share(t), closeTo(.2, 1e-3));
    },
  );

  testWidgets(
    'a mark with a name catches the knob close by, and leaves it free',
    (t) async {
      await t.pumpWidget(stage(one(ticks: named)));
      final finger = await pull(t, .4, .02 * wide);
      expect(value, closeTo(.42, 1e-6));
      expect(share(t), closeTo(.42, .004));
      await finger.moveBy(const Offset(.04 * wide, 0));
      await frame(t);
      expect((value, felt), (.5, 1));
      expect(share(t), closeTo(.484, .004), reason: 'drawn to the mark');
      await finger.moveBy(const Offset(.08 * wide, 0));
      await frame(t);
      expect((value, felt), (.5, 1));
      await finger.moveBy(const Offset(.02 * wide, 0));
      await frame(t);
      expect(value, closeTo(.56, 1e-6));
      expect(felt, 1);
      await leave(t, finger);
      expect(share(t), closeTo(.56, 1e-3));
    },
  );

  testWidgets('the keys go from mark to mark, or stop at one with a name', (
    t,
  ) async {
    await t.pumpWidget(stage(one(ticks: plain)));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    for (final (key, to) in [
      (LogicalKeyboardKey.arrowRight, .6),
      (LogicalKeyboardKey.arrowRight, .8),
      (LogicalKeyboardKey.arrowLeft, .6),
      (LogicalKeyboardKey.end, 1.0),
      (LogicalKeyboardKey.home, .0),
    ]) {
      await t.sendKeyEvent(key);
      await t.pump();
      expect(value, to, reason: key.debugName);
    }
    await t.pumpAndSettle();
    expect(share(t), closeTo(0, 1e-3));
    value = .43;
    await t.pumpWidget(stage(one(ticks: named)));
    for (final to in [.48, .5, .55]) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(value, closeTo(to, 1e-9));
    }
  });

  testWidgets('a screen reader hears a mark\'s name as the value there', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    value = .5;
    await t.pumpWidget(stage(one(ticks: named)));
    final node = find.semantics.byLabel('Volume');
    expect(
      node,
      isSemantics(value: 'Middle', increasedValue: '55%', isSlider: true),
    );
    t.semantics.increase(node);
    await t.pump();
    expect(value, closeTo(.55, 1e-9));
    await t.pumpWidget(stage(one(ticks: named, says: (v) => 'at $v')));
    t.semantics.decrease(node);
    await t.pump();
    expect(node, isSemantics(value: 'Middle', increasedValue: 'at 0.55'));
    heard.dispose();
  });

  for (final dir in TextDirection.values) {
    testWidgets('the colour runs from the neutral value, ${dir.name}', (
      t,
    ) async {
      await ready(t);
      final right = dir == TextDirection.ltr ? 1 : -1;
      for (final (to, side) in [(.8, 1), (-.8, -1)]) {
        value = to;
        await t.pumpWidget(
          stage(
            one(min: -1, neutral: 0),
            way: dir,
            color: const Color(0xFFFFFFFF),
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t), middle = t.getCenter(it);
        bool blue(double x) => seen.colour(middle + Offset(x, 0))[0] < 60;
        expect(
          (blue(30.0 * side * right), blue(-30.0 * side * right)),
          (true, false),
        );
        expect(blue(-150.0 * right), false, reason: 'at the start');
      }
    });
  }

  group('without a knob', () {
    testWidgets('a finger pulls it from anywhere, a tap does nothing', (
      t,
    ) async {
      await t.pumpWidget(stage(one(knob: false)));
      expect(t.getSize(it).height, 44);
      await t.tapAt(on(t, .9));
      await t.pumpAndSettle();
      expect(told, isEmpty);
      final finger = await pull(t, .9, -.25 * wide);
      expect(value, closeTo(.15, 1e-6), reason: 'as far as the finger went');
      await finger.moveBy(const Offset(-.3 * wide, 0));
      expect((value, felt), (0, 1));
      await leave(t, finger);
    });

    testWidgets('its line gets higher under a finger, and back', (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(one(knob: false), color: const Color(0xFFFFFFFF)),
      );
      await t.pumpAndSettle();
      Future<int> high() async {
        final seen = await see(t), at = t.getCenter(it) - const Offset(120, 0);
        return [
          for (var y = -15; y < 15; y++)
            if (seen.colour(at + Offset(0, y.toDouble()))[0] < 128) y,
        ].length;
      }

      expect(await high(), closeTo(7, 1));
      final finger = await t.startGesture(on(t, .4));
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(await high(), closeTo(15, 1));
      await leave(t, finger);
      expect(await high(), closeTo(7, 1));
      // Its colour goes as far along all of it as the value.
      final seen = await see(t), start = t.getTopLeft(it).dx;
      final y = t.getCenter(it).dy;
      expect(seen.colour(Offset(start + .4 * wide - 3, y))[0], lessThan(60));
      expect(
        seen.colour(Offset(start + .4 * wide + 3, y))[0],
        greaterThan(200),
      );
    });

    testWidgets('the keys move it, with a ring round the line', (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(one(knob: false), color: const Color(0xFFC0C0C0)),
      );
      final rest = await see(t);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final ring = (await see(t)).changed(rest), at = t.getRect(it);
      printOnFailure('$ring round $at');
      expect(ring.left, inInclusiveRange(at.left - 6, at.left));
      expect(ring.right, inInclusiveRange(at.right, at.right + 6));
      expect(ring.height, closeTo(7 + 2 * 4, 1));
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(value, closeTo(.45, 1e-9));
    });

    testWidgets('on a Mac a click fetches it', (t) async {
      await t.pumpWidget(GlassSizes.desktop(child: stage(one(knob: false))));
      final box = t.getRect(it);
      final mouse = await t.startGesture(
        Offset(box.left + 10 + .8 * (wide - 20), box.center.dy),
        kind: PointerDeviceKind.mouse,
      );
      expect(value, closeTo(.8, .01));
      await mouse.up();
      await t.pumpAndSettle();
    });
  });

  group('on a Mac', () {
    const white = Color(0xFFFFFFFF);
    // How dark the page is in the names' row, box by box of a point.
    Future<List<bool>> names(
      WidgetTester t,
      List<GlassSliderTick> ticks, {
      double width = 200,
      double text = 1,
      TextDirection dir = TextDirection.ltr,
    }) async {
      await ready(t);
      await t.pumpWidget(
        GlassSizes.desktop(
          child: stage(
            one(ticks: ticks, width: width),
            color: white,
            text: text,
            way: dir,
          ),
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t), box = t.getRect(it);
      return [
        for (var x = 0; x < width; x++)
          seen.colour(Offset(box.left + x + .5, box.bottom - 4 * text))[0] <
              128,
      ];
    }

    int words(List<bool> row) => [
      for (var i = 0; i < row.length; i++)
        if (row[i] && (i == 0 || !row[i - 1])) i,
    ].length;

    for (final dir in TextDirection.values) {
      testWidgets('marks have their names, the outer ones flush, ${dir.name}', (
        t,
      ) async {
        final row = await names(t, named, dir: dir);
        expect(words(row), 3);
        expect((row.first, row.last), (true, true));
        // Each letter of a test is as wide as it is high: 3, 6 and 4 of them.
        final low = dir == TextDirection.ltr ? 30 : 40;
        expect((row[low - 2], row[low + 2]), (true, false));
      });
    }

    testWidgets('names that would run into another are left out', (t) async {
      expect(words(await names(t, named, text: 2)), 2);
      expect(words(await names(t, named, text: 4)), 1);
      // Close ones stand side by side where there is room.
      expect(
        words(
          await names(t, const [
            GlassSliderTick(.2, label: 'AB'),
            GlassSliderTick(.25, label: 'CD'),
            GlassSliderTick(.9, label: 'EF'),
          ]),
        ),
        3,
      );
    });

    testWidgets('off, its line has no colour and its knob stays white', (
      t,
    ) async {
      await ready(t);
      for (final enabled in [true, false]) {
        await t.pumpWidget(
          GlassSizes.desktop(
            child: stage(one(enabled: enabled), color: white),
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t), box = t.getRect(it);
        final line = seen.colour(Offset(box.left + 40, box.center.dy));
        final empty = seen.colour(Offset(box.right - 40, box.center.dy));
        final knob = seen.colour(
          Offset(box.left + 10 + .4 * (wide - 20), box.center.dy),
        );
        expect(line, enabled ? [0, 136, 255] : [234, 234, 234]);
        expect(empty[0], closeTo(230, 1));
        expect(knob[0], 255);
      }
    });
  });

  testWidgets(
    'an iPhone\'s marks are dots under the line, darker for more contrast',
    (t) async {
      await ready(t);
      Future<int> dot({bool contrast = false, Brightness? brightness}) async {
        final dark = brightness == Brightness.dark;
        await t.pumpWidget(
          stage(
            one(ticks: plain),
            contrast: contrast,
            brightness: brightness ?? Brightness.light,
            color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t);
        return seen.colour(on(t, .8) + const Offset(0, 8.3))[0];
      }

      expect(await dot(), closeTo(198, 3));
      expect(await dot(contrast: true), lessThan(130));
      expect(await dot(brightness: Brightness.dark), closeTo(56, 3));
      expect(
        await dot(contrast: true, brightness: Brightness.dark),
        greaterThan(110),
      );
    },
  );

  testWidgets('a span rests on steps and marks too', (t) async {
    var values = const RawRangeValues(1, 4);
    Widget range({double? step, List<GlassSliderTick>? ticks}) => stage(
      SizedBox(
        width: wide,
        child: StatefulBuilder(
          builder: (context, set) => GlassRangeSlider(
            values: values,
            max: 5,
            step: step,
            ticks: ticks,
            onChanged: (v) => set(() => values = v),
          ),
        ),
      ),
    );
    await t.pumpWidget(range(step: 1));
    final box = t.getRect(find.byType(GlassRangeSlider));
    Offset at(double share) =>
        Offset(box.left + 37 / 2 + share * way, box.center.dy);
    var finger = await t.startGesture(at(.2));
    await finger.moveBy(const Offset(10, 0));
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(15, 0));
      expect(values.start, values.start.roundToDouble());
    }
    expect((values.start, values.end), (3, 4), reason: 'a step before it');
    await leave(t, finger);
    values = const RawRangeValues(0, 5);
    await t.pumpWidget(
      range(
        ticks: [
          for (final v in [0.0, 1.0, 3.0, 5.0]) GlassSliderTick(v),
        ],
      ),
    );
    await t.pumpAndSettle();
    finger = await t.startGesture(at(0));
    await finger.moveBy(const Offset(10, 0));
    await finger.moveBy(const Offset(.5 * wide, 0));
    await leave(t, finger);
    expect((values.start, values.end), (3, 5));
  });

  test('what can\'t be is said', () {
    expect(
      () => GlassSlider(value: 0, neutralValue: 2, onChanged: (_) {}),
      throwsAssertionError,
    );
    expect(
      () => GlassSlider(value: 0, step: 0, onChanged: (_) {}),
      throwsAssertionError,
    );
  });
  testWidgets('a mark past the end is said', (t) async {
    await t.pumpWidget(stage(one(ticks: const [GlassSliderTick(2)])));
    expect(t.takeException(), isAssertionError);
  });
}
