import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Where a list 2000 long in a view [d] high, under a large title, lies after the finger moves it by [steps], from [pixels].
double drive(double pixels, Iterable<double> steps, [double d = 956]) {
  const physics = GlassBouncingScrollPhysics(largeTitle: true);
  for (final s in steps) {
    final at = FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: 2000 - d,
      pixels: pixels,
      viewportDimension: d,
      axisDirection: AxisDirection.down,
      devicePixelRatio: 3,
    );
    pixels -= physics.applyPhysicsToUserOffset(at, s);
  }
  return pixels;
}

// How far past its edge a list [d] long under a large title lies when the finger has gone [finger] past it.
double curve(double finger, [double d = 956]) =>
    37.8 * (1 - math.exp(-finger / 46.4)) +
    .626 * d * (1 - math.exp(-finger / (1.185 * d)));

// Recordings of deep pulls on lists under a large title, the title's top read in every frame while the finger moves at 150 points a
// second (300 in the first): the finger from where it touched and the list past its edge, the median of the frames within 3 points of each
// finger. The list starts moving once the finger has gone [start] (the platform's touch slop; a Flutter drag counts from there too). Each
// is: its list's length, start, points.
const films = {
  'iPhone, 300 points a second': (
    956.0,
    10.0,
    [
      (30, 24),
      (40, 33),
      (60, 54),
      (75, 63),
      (90, 71),
      (120, 89),
      (150, 103),
      (200, 128),
      (250, 149),
      (300, 172),
      (360, 197),
    ],
  ),
  'iPhone': (
    956.0,
    10.5,
    [
      (30, 20),
      (40, 31),
      (60, 51),
      (75, 63),
      (90, 72),
      (120, 87),
      (150, 103),
      (200, 128),
      (250, 150),
      (300, 173),
      (360, 198),
      (450, 232),
      (520, 257),
      (600, 283),
    ],
  ),
  'iPad upright': (
    1210.0,
    13.5,
    [
      (30, 18),
      (40, 27),
      (60, 49),
      (75, 62),
      (90, 70),
      (120, 86),
      (150, 102),
      (200, 127),
      (250, 151),
      (300, 175),
      (360, 201),
      (450, 238),
      (520, 265),
    ],
  ),
  'iPad on its side': (
    834.0,
    13.5,
    [
      (30, 19),
      (40, 27),
      (60, 48),
      (75, 62),
      (90, 70),
      (120, 86),
      (150, 104),
      (200, 128),
      (250, 151),
      (300, 172),
      (450, 228),
      (600, 268),
    ],
  ),
};

void main() {
  test(
    'pulled past the top it gives as an iPhone does, in steps of any size',
    () {
      for (final film in ['iPhone, 300 points a second', 'iPhone']) {
        final (d, start, points) = films[film]!;
        for (final (f, apple) in points) {
          final finger = f - start,
              steps = [
                ...List.filled(finger.floor(), 1.0),
                finger - finger.floor(),
              ];
          final list = -drive(0, steps, d);
          expect(list, closeTo(curve(finger, d), 1e-6));
          expect(list, closeTo(apple, 4), reason: '$film: $f');
          expect(-drive(0, [finger], d), closeTo(list, 1e-6));
        }
      }
    },
  );

  test(
    'a longer or a shorter list gives as an iPad does, upright and on its side',
    () {
      for (final film in ['iPad upright', 'iPad on its side']) {
        final (d, start, points) = films[film]!;
        for (final (f, apple) in points) {
          final list = -drive(0, [f - start], d);
          expect(list, closeTo(curve(f - start, d), 1e-6));
          expect(list, closeTo(apple, 5), reason: '$film: $f');
        }
      }
    },
  );

  test('going back retraces the pull, and goes one to one from the edge', () {
    final out = drive(0, List.filled(200, 1.0));
    expect(drive(out, List.filled(200, -1.0)), closeTo(0, 1e-6));
    expect(drive(out, [-260]), closeTo(60, 1e-6));
  });

  test('a step that reaches the edge goes one to one up to it', () {
    expect(drive(10, [40]), closeTo(-curve(30), 1e-6));
    expect(drive(10, [5]), 5);
  });

  test('the bottom edge is the same', () {
    expect(
      drive(1044, List.filled(150, -1.0)) - 1044,
      closeTo(curve(150), 1e-6),
    );
    expect(drive(1034, [-40]) - 1044, closeTo(curve(30), 1e-6));
    expect(drive(790, [-300], 1210) - 790, closeTo(curve(300, 1210), 1e-6));
  });

  test('a glass app scrolls with it on iOS and macOS only', () {
    for (final (platform, glass) in const [
      (TargetPlatform.iOS, true),
      (TargetPlatform.macOS, true),
      (TargetPlatform.android, false),
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      final context = _Context();
      expect(
        const GlassScrollBehavior().getScrollPhysics(context)
            is GlassBouncingScrollPhysics,
        glass,
        reason: '$platform',
      );
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets(
    'a list under no large title pulled down by a finger follows its own curve',
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final controller = ScrollController();
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ScrollConfiguration(
            behavior: const GlassScrollBehavior(),
            child: ListView(
              controller: controller,
              children: [
                for (var i = 0; i < 60; i++)
                  SizedBox(height: 44, child: Text('Row $i')),
              ],
            ),
          ),
        ),
      );
      final g = await t.startGesture(const Offset(200, 200));
      for (var i = 0; i < 20; i++) {
        await g.moveBy(const Offset(0, 10));
        await t.pump(const Duration(milliseconds: 16));
      }
      // The drag starts once the finger has moved past the touch slop (18), from where it is then. With no large title over it the list
      // gives .426 d (1 - e^(-f / .68 d)) (page_give_test).
      double plain(double f) => .426 * 600 * (1 - math.exp(-f / (.68 * 600)));
      expect(
        -controller.offset,
        inInclusiveRange(plain(200 - 18) - 1, plain(200) + 1),
      );
      await g.up();
      await t.pumpAndSettle();
      expect(controller.offset, 0);
      debugDefaultTargetPlatformOverride = null;
    },
  );
}

// A context with nothing above it: no platform scope, so the device's platform decides.
class _Context extends Fake implements BuildContext {
  @override
  T? dependOnInheritedWidgetOfExactType<T extends InheritedWidget>({
    Object? aspect,
  }) => null;
}
