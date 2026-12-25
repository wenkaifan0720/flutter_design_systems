import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

// A sheet goes down behind a lower one that is opened from it, and comes up again as that goes, as on the iOS 27.2 simulator.
void main() {
  const first = Key('first'), second = Key('second'), third = Key('third');
  const frame = Duration(milliseconds: 16);
  late List<bool> open;
  late List<List<double>?> heights;
  late StateSetter set;
  late bool desk;
  double? undimmed;
  setUp(() {
    desk = false;
    undimmed = null;
    open = [false, false, false];
    heights = [
      [.5],
      [240],
      [150],
    ];
  });

  Widget sheet(int at, Key key, Widget child, {double? high}) => GlassSheet(
    open: open[at],
    heights: heights[at],
    undimmedUpTo: at == 0 ? undimmed : null,
    onOpenChanged: (on) => set(() => open[at] = on),
    semanticLabel: '$at',
    content: (_) => SizedBox(
      key: key,
      width: double.infinity,
      height: high ?? double.infinity,
      child: at == 2
          ? null
          : sheet(at + 1, at == 0 ? second : third, const SizedBox.expand()),
    ),
    child: child,
  );

  Future<void> show(
    WidgetTester t, {
    double? high,
    bool still = false,
    Size size = const Size(402, 874),
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
    if (still) {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    }
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            final all = sheet(0, first, const SizedBox.expand(), high: high);
            return desk
                ? GlassSizes.desktop(child: all)
                : GlassSizes.touch(child: all);
          },
        ),
      ),
    );
    set(() => open[0] = true);
    await t.pumpAndSettle();
  }

  Future<void> turn(WidgetTester t, int at, {required bool on}) async {
    set(() => open[at] = on);
    await t.pumpAndSettle();
  }

  // The glass a sheet's content lies on.
  Rect glass(WidgetTester t, Key key) => t.getRect(
    find.ancestor(of: find.byKey(key), matching: find.byType(GlassPane)).first,
  );

  // Whether anything of what lies on a sheet is drawn, and whether something is cut out of a sheet.
  bool drawn(Key key) {
    RenderObject? at = find.byKey(key).evaluate().single.renderObject;
    while (at != null && !at.isRepaintBoundary) {
      at = at.parent;
    }
    return at!.debugLayer?.attached ?? false;
  }

  bool cut(WidgetTester t) => t.layers.whereType<ClipPathLayer>().any(
    (clip) => clip.clipPath!.fillType == PathFillType.evenOdd,
  );

  testWidgets('the glass of the other shows the page, not what it hides', (
    t,
  ) async {
    await show(t);
    expect(drawn(first), isTrue);
    expect(cut(t), isFalse);
    set(() => open[1] = true);
    var seen = 0;
    for (var i = 0; i < 40; i++) {
      await t.pump(frame);
      if (find.byKey(second).evaluate().isEmpty) continue;
      final one = glass(t, first), over = glass(t, second);
      if (over.top > 870 || one.top > over.top - 1) continue;
      seen++;
      expect(drawn(first), isTrue, reason: '$i');
      expect(cut(t), isTrue, reason: '$i');
    }
    expect(seen, greaterThan(5));
    await t.pumpAndSettle();
    expect(drawn(first), isFalse);
    expect(drawn(second), isTrue);
    await turn(t, 1, on: false);
    expect(drawn(first), isTrue);
    expect(cut(t), isFalse);
    // A higher one hides all of it too, and one that is opaque isn't seen through.
    heights[1] = [600];
    await turn(t, 1, on: true);
    expect(drawn(first), isFalse);
    await turn(t, 1, on: false);
    await turn(t, 0, on: false);
    heights = [
      [1],
      [240],
      [150],
    ];
    await turn(t, 0, on: true);
    await turn(t, 1, on: true);
    expect(drawn(first), isTrue);
    expect(cut(t), isFalse);
  });

  for (final (name, high) in [
    ('one of a height', null),
    ('one as high as its content', 400.0),
  ]) {
    testWidgets('$name goes behind a lower one and comes back', (t) async {
      if (high != null) heights[0] = null;
      await show(t, high: high);
      final was = glass(t, first), room = t.getSize(find.byKey(first));
      await turn(t, 1, on: true);
      final over = glass(t, second);
      expect(over.top, greaterThan(was.top + 100));
      expect(glass(t, first), over);
      // What lies on it goes down with its upper edge and keeps its room.
      expect(t.getSize(find.byKey(first)), room);
      expect(t.getTopLeft(find.byKey(first)).dy, over.top);
      await turn(t, 1, on: false);
      expect(glass(t, first), was);
      expect(t.getSize(find.byKey(first)), room);
    });
  }

  testWidgets('it is as far down as the other is up, and back', (t) async {
    await show(t);
    final top = glass(t, first).top;
    await turn(t, 1, on: true);
    final down = glass(t, second).top;
    await turn(t, 1, on: false);
    for (final on in [true, false]) {
      set(() => open[1] = on);
      await t.pump();
      var seen = 0;
      for (var i = 0; i < 60; i++) {
        await t.pump(frame);
        if (find.byKey(second).evaluate().isEmpty) continue;
        final came = (874 - glass(t, second).top) / (874 - down),
            at = (glass(t, first).top - top) / (down - top);
        if (came <= .1 || came >= .95) continue;
        seen++;
        expect(at, closeTo(came, .1), reason: '$on, $i');
      }
      expect(seen, greaterThan(5));
      await t.pumpAndSettle();
    }
  });

  testWidgets(
    'a finger that pulls the other down leaves it there until that closes',
    (t) async {
      await show(t);
      final was = glass(t, first);
      await turn(t, 1, on: true);
      final down = glass(t, first);
      var finger = await t.startGesture(
        glass(t, second).topCenter + const Offset(0, 20),
      );
      Future<void> pull(int steps, double by) async {
        for (var i = 0; i < steps; i++) {
          await finger.moveBy(Offset(0, by));
          await t.pump(frame);
        }
        await t.pump(const Duration(milliseconds: 300));
      }

      await pull(10, 9);
      expect(glass(t, second).top, greaterThan(down.top + 60));
      expect(glass(t, first), down);
      await finger.up();
      await t.pumpAndSettle();
      expect(open[1], isTrue);
      expect(glass(t, first), down);
      finger = await t.startGesture(
        glass(t, second).topCenter + const Offset(0, 20),
      );
      await pull(20, 9);
      expect(glass(t, first), down);
      await finger.up();
      await t.pumpAndSettle();
      expect(open[1], isFalse);
      expect(glass(t, first), was);
    },
  );

  for (final dark in [false, true]) {
    testWidgets(
      'the one behind is shaded, dark: $dark, as far as the other is over it',
      (t) async {
        if (dark) {
          t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
          addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
        }
        double veil() {
          final box = t
              .renderObjectList<RenderCustomPaint>(
                find.ancestor(
                  of: find.byKey(first),
                  matching: find.byType(CustomPaint),
                ),
              )
              .firstWhere(
                (box) => '${box.foregroundPainter.runtimeType}' == '_Veil',
              );
          var there = 0.0;
          box.foregroundPainter!.paint(_Shades((a) => there = a), box.size);
          return there;
        }

        await show(t);
        expect(veil(), 0);
        set(() => open[1] = true);
        await t.pump();
        var last = 0.0;
        for (var i = 0; i < 40; i++) {
          await t.pump(frame);
          expect(veil(), greaterThanOrEqualTo(last));
          last = veil();
        }
        await t.pumpAndSettle();
        final most = dark ? .286 : .12;
        expect(veil(), closeTo(most, .001));
        final finger = await t.startGesture(
          glass(t, second).topCenter + const Offset(0, 20),
        );
        for (var i = 0; i < 10; i++) {
          await finger.moveBy(const Offset(0, 9));
          await t.pump(frame);
        }
        expect(veil(), inExclusiveRange(most * .5, most * .9));
        await finger.up();
        await t.pumpAndSettle();
        await turn(t, 1, on: false);
        expect(veil(), 0);
        // One at its full height gets darker as the page does.
        heights[0] = [1];
        await t.pumpAndSettle();
        await turn(t, 1, on: true);
        expect(veil(), 0);
      },
    );
  }

  // The page beside them, in its light and under one sheet.
  testWidgets('the page is no darker under two', (t) async {
    double shade() {
      var light = 1.0;
      for (final paint in t.renderObjectList<RenderCustomPaint>(
        find.byType(CustomPaint),
      )) {
        final painter = paint.painter;
        if (painter == null || '${painter.runtimeType}' != '_Shade') continue;
        painter.paint(_Shades((a) => light *= 1 - a), paint.size);
      }
      return 1 - light;
    }

    await show(t);
    final one = shade();
    expect(one, closeTo(.2, .001));
    await turn(t, 1, on: true);
    expect(shade(), closeTo(one, .001));
    await turn(t, 1, on: false);
    await turn(t, 0, on: false);
    // Over one that leaves the page as it is the other darkens that, and takes it with it.
    undimmed = .5;
    await turn(t, 0, on: true);
    expect(shade(), 0);
    await turn(t, 1, on: true);
    expect(shade(), closeTo(one, .001));
    set(() => open[0] = false);
    await t.pump();
    var last = one;
    for (var i = 0; i < 40; i++) {
      await t.pump(frame);
      expect(shade(), lessThanOrEqualTo(last + .001));
      last = shade();
    }
    expect(last, closeTo(0, .001));
    await t.pumpAndSettle();
    undimmed = null;
    set(() => open[1] = false);
    // Over one at its full height the other darkens that.
    heights[0] = [1];
    await turn(t, 0, on: true);
    await turn(t, 1, on: true);
    expect(shade(), closeTo(1 - .8 * .88, .001));
  });

  testWidgets('closed under the other, it takes that with it', (t) async {
    await show(t);
    await turn(t, 1, on: true);
    final at = glass(t, second).top;
    set(() => open[0] = false);
    await t.pump();
    var last = at, seen = 0;
    for (var i = 0; i < 60; i++) {
      await t.pump(frame);
      if (find.byKey(second).evaluate().isEmpty) break;
      final now = glass(t, second).top;
      expect(now, greaterThanOrEqualTo(last));
      expect(glass(t, first).top, closeTo(now, .01));
      if (now > last) seen++;
      last = now;
    }
    expect(last, greaterThan(840));
    expect(seen, greaterThan(8));
    await t.pumpAndSettle();
    expect(find.byKey(first), findsNothing);
  });

  testWidgets('at its full height, or lower, it stays', (t) async {
    for (final high in [1.0, 200.0]) {
      open = [false, false, false];
      heights[0] = [high];
      await show(t);
      final was = glass(t, first);
      await turn(t, 1, on: true);
      expect(glass(t, first), was, reason: '$high');
      await turn(t, 1, on: false);
      await turn(t, 0, on: false);
    }
  });

  testWidgets('a third takes both down, and each comes back', (t) async {
    await show(t);
    final was = glass(t, first);
    await turn(t, 1, on: true);
    final one = glass(t, second);
    await turn(t, 2, on: true);
    final low = glass(t, third);
    expect(low.top, greaterThan(one.top + 50));
    expect(glass(t, second), low);
    expect(glass(t, first), low);
    await turn(t, 2, on: false);
    expect(glass(t, second), one);
    expect(glass(t, first), one);
    await turn(t, 1, on: false);
    expect(glass(t, first), was);
  });

  testWidgets('it goes no lower than the lowest place of the other', (t) async {
    heights[0] = [600];
    heights[1] = [240, 400];
    await show(t);
    final was = glass(t, first);
    await turn(t, 1, on: true);
    expect(glass(t, first), glass(t, second));
    final finger = await t.startGesture(glass(t, second).topCenter);
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(0, -8));
      await t.pump(frame);
    }
    await finger.up();
    await t.pumpAndSettle();
    expect(glass(t, second).height, greaterThan(400));
    expect(glass(t, first), glass(t, second));
    await turn(t, 1, on: false);
    expect(glass(t, first), was);
  });

  testWidgets('taken off the page while it is open, it lets go', (t) async {
    await show(t);
    final was = glass(t, first);
    await turn(t, 1, on: true);
    expect(glass(t, first).top, greaterThan(was.top + 100));
    // Both close at once: the first goes down from where it is.
    set(() => open = [false, false, false]);
    await t.pumpAndSettle();
    expect(find.byKey(first), findsNothing);
    set(() => open[0] = true);
    await t.pumpAndSettle();
    expect(glass(t, first), was);
  });

  testWidgets('where nothing may move it is there at once', (t) async {
    await show(t, still: true);
    final was = glass(t, first);
    set(() => open[1] = true);
    for (var i = 0; i < 3; i++) {
      await t.pump(frame);
    }
    expect(glass(t, first), glass(t, second));
    set(() => open[1] = false);
    for (var i = 0; i < 3; i++) {
      await t.pump(frame);
    }
    expect(glass(t, first), was);
  });

  testWidgets('so does a card, but on a Mac', (t) async {
    heights[0] = null;
    await show(t, high: 500, size: const Size(1024, 1366));
    final was = glass(t, first);
    heights[1] = [240];
    await turn(t, 1, on: true);
    expect(glass(t, second).height, 240);
    expect(glass(t, second).bottom, was.bottom);
    expect(glass(t, first), glass(t, second));
    await turn(t, 1, on: false);
    expect(glass(t, first), was);
    await turn(t, 0, on: false);
    desk = true;
    await turn(t, 0, on: true);
    final mac = glass(t, first);
    await turn(t, 1, on: true);
    expect(glass(t, first), mac);
  });
}

// Tells how much of black is laid over all.
class _Shades extends Fake implements Canvas {
  _Shades(this.on);

  final void Function(double alpha) on;

  @override
  void drawRect(Rect rect, Paint paint) => on(paint.color.a);

  @override
  void drawPath(Path path, Paint paint) => on(paint.color.a);

  @override
  void drawColor(Color color, BlendMode mode) => on(color.a);

  @override
  void drawPaint(Paint paint) => on(paint.color.a);
}
