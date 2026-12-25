import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

// A sheet at the full height of the room, as Apple's at its large height (iPhone 17
// Pro Max simulator, iOS 27.2). There it is opaque, white or 28, 28, 30 in the dark, and as wide as the screen from the safe area to the
// foot. On its way there it comes out of its margin as far as it has come, and turns opaque as far as it has come; a finger that takes it
// across the middle turns it on its own spring, critically damped at 18.3 to 18.6 a second. A highest place short of the full height
// stays glass.
void main() {
  late bool open, keeps; // open; and stays so when asked to close
  double? height; // the one the app sets
  setUp(() {
    height = null;
    open = true;
    keeps = false;
  });
  final pane = find.byType(GlassPane);
  final fill = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Opaque',
  );

  Widget page(
    List<double> heights, {
    bool dark = false,
    bool still = false,
    Size size = const Size(440, 956),
  }) => MediaQuery(
    data: MediaQueryData(
      size: size,
      padding: const EdgeInsets.only(top: 62, bottom: 34),
      platformBrightness: dark ? Brightness.dark : Brightness.light,
      disableAnimations: still,
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Overlay.wrap(
          child: StatefulBuilder(
            builder: (context, set) => GlassSheet(
              open: open,
              heights: heights,
              height: height,
              onOpenChanged: (on) => set(() => open = on || keeps),
              content: (context) => const SizedBox.expand(),
              child: ColoredBox(
                color: dark ? const Color(0xFF1C2B47) : const Color(0xFF2E4A7A),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> show(
    WidgetTester t,
    List<double> heights, {
    bool dark = false,
    bool still = false,
    Size size = const Size(440, 956),
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(page(heights, dark: dark, still: still, size: size));
    await t.pumpAndSettle();
  }

  Rect sheet(WidgetTester t) => t.getRect(pane);
  double top(WidgetTester t) => sheet(t).top;

  // The opaque colour over its glass, or null where there is none.
  Color? opaque(WidgetTester t) {
    Color? seen;
    expect(
      t.renderObject(fill),
      paints..everything((method, args) {
        if (method == #drawPath) seen = (args[1] as Paint).color;
        return true;
      }),
    );
    return seen;
  }

  double shown(WidgetTester t) => opaque(t)?.a ?? 0;
  double? foot(WidgetTester t) => t.widget<GlassPane>(pane).shape.bottom;
  Future<void> grab(WidgetTester t) async {
    await t.tap(find.bySemanticsLabel('Drag handle'));
  }

  const frame = Duration(microseconds: 16667);
  double spring(double w, int frames) =>
      1 - (1 + w * frames / 60) * math.exp(-w * frames / 60);

  testWidgets(
    'at the full height it is opaque and as wide as the screen, from the safe area to the foot, with square lower corners',
    (t) async {
      for (final dark in [false, true]) {
        open = true;
        await show(t, const [.5, 1], dark: dark);
        expect(opaque(t), isNull, reason: 'glass at the lower height');
        expect(sheet(t).left, 8);
        expect(sheet(t).bottom, 956 - 8);
        expect(foot(t), 52.5);
        await grab(t);
        await t.pumpAndSettle();
        expect(sheet(t), const Rect.fromLTRB(0, 62, 440, 956));
        expect(opaque(t)?.toARGB32(), dark ? 0xFF1C1C1E : 0xFFFFFFFF);
        expect(foot(t), 0);
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'on its way by the grabber it is as opaque and as far out of its margin as it has come, both ways',
    (t) async {
      await show(t, const [.5, 1]);
      for (final up in [true, false]) {
        final from = top(t), to = up ? 62.0 : 956 - 8 - .5 * (956 - 62 - 16);
        await grab(t);
        await t.pump();
        for (var i = 0; i < 24; i++) {
          await t.pump(frame);
          final come = (top(t) - from) / (to - from);
          if (come <= 0 || come >= 1) continue;
          expect(
            shown(t),
            closeTo(up ? come : 1 - come, .01),
            reason: '${up ? 'up' : 'down'}, frame $i',
          );
          expect(
            sheet(t).left,
            closeTo(8 * (up ? 1 - come : come), .05),
            reason: 'out of its margin, frame $i',
          );
          // Its lower corners follow the screen's, and are square once it is less than a quarter of a point from it.
          expect(
            foot(t),
            sheet(t).left < .25 ? 0 : closeTo(52.5 + 8 - sheet(t).left, .05),
            reason: 'its lower corners, frame $i',
          );
        }
        await t.pumpAndSettle();
        expect(top(t), closeTo(to, .5));
        expect(shown(t), up ? 1 : 0);
      }
    },
  );

  // Up, then down, slowly: where it turns and how.
  Future<(double, List<double>)> across(
    WidgetTester t, {
    required bool up,
  }) async {
    final g = await t.startGesture(Offset(220, top(t) + 200));
    var turned = double.nan;
    final after = <double>[];
    for (var i = 0; i < 260; i++) {
      await g.moveBy(Offset(0, up ? -2 : 2));
      await t.pump(frame);
      final now = up ? shown(t) : 1 - shown(t);
      if (now > 0 && turned.isNaN) turned = top(t);
      if (!turned.isNaN) after.add(now);
      if (after.length > 12) break;
    }
    await g.up();
    await t.pumpAndSettle();
    return (turned, after);
  }

  testWidgets(
    'a finger that takes it across the middle turns it there, on its own spring, both ways',
    (t) async {
      await show(t, const [.5, 1]);
      final low = top(t), middle = (low + 62) / 2;
      final (upAt, upWay) = await across(t, up: true);
      expect(top(t), 62);
      // Apple's: from 3 points past the middle going up, 9 going down; ours 6 both ways.
      expect(
        upAt,
        inInclusiveRange(middle - 9, middle - 3),
        reason: 'turns past the middle, going up',
      );
      final (downAt, downWay) = await across(t, up: false);
      expect(
        downAt,
        inInclusiveRange(middle + 3, middle + 9),
        reason: 'turns past the middle, going down',
      );
      for (final way in [upWay, downWay]) {
        for (final i in [3, 6, 10]) {
          expect(
            way[i - 1],
            inInclusiveRange(spring(18.3, i - 1) - .02, spring(18.6, i) + .02),
            reason: 'frame $i',
          );
        }
      }
    },
  );

  testWidgets(
    'let go short of the middle on its way up, it turns as it goes, as far as it has come',
    (t) async {
      await show(t, const [.5, 1]);
      final from = top(t), g = await t.startGesture(Offset(220, from + 200));
      for (var i = 1; i <= 8; i++) {
        await g.moveBy(const Offset(0, -12), timeStamp: frame * i);
        await t.pump(frame);
      }
      expect(shown(t), 0);
      final at = top(t);
      await g.up();
      for (var i = 0; i < 20; i++) {
        await t.pump(frame);
        final come = (top(t) - at) / (62 - at);
        if (come > 0 && come < 1) {
          expect(shown(t), closeTo(come, .01), reason: 'frame $i');
        }
      }
      await t.pumpAndSettle();
      expect(top(t), 62);
      expect(shown(t), 1);
    },
  );

  testWidgets(
    'a sheet whose only height is the full one is opaque and as wide as the screen as it comes and goes',
    (t) async {
      open = false;
      await show(t, const [1]);
      open = true;
      await t.pumpWidget(page(const [1]));
      for (var i = 0; i < 20; i++) {
        await t.pump(frame);
        if (pane.evaluate().isEmpty || sheet(t).top >= 956) continue;
        expect(shown(t), 1, reason: 'coming, frame $i');
        expect(sheet(t).width, 440);
      }
      await t.pumpAndSettle();
      expect(sheet(t), const Rect.fromLTRB(0, 62, 440, 956));
      open = false;
      await t.pumpWidget(page(const [1]));
      for (var i = 0; i < 6; i++) {
        await t.pump(frame);
        if (pane.evaluate().isNotEmpty) {
          expect(shown(t), 1, reason: 'going, frame $i');
        }
      }
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'a highest place short of the full height stays glass, in its margin',
    (t) async {
      await show(t, const [.5, .9]);
      await grab(t);
      await t.pumpAndSettle();
      expect(opaque(t), isNull);
      expect(sheet(t).left, 8);
      expect(foot(t), 52.5);
    },
  );

  // A finger pulls it down by [by] in [ms] and lets go, a frame every 16 ms. How high and how opaque it was then, and in each frame after it.
  Future<List<(double, double)>> pulled(
    WidgetTester t,
    double by,
    int ms, {
    int held = 0,
  }) async {
    final finger = await t.startGesture(
      sheet(t).topCenter + const Offset(0, 14),
    );
    final steps = ms ~/ 8;
    for (var i = 1; i <= steps; i++) {
      await finger.moveBy(
        Offset(0, by / steps),
        timeStamp: Duration(milliseconds: 8 * i),
      );
      if (i.isEven) await t.pump(const Duration(milliseconds: 16));
    }
    if (held > 0) {
      await t.pump(Duration(milliseconds: held));
      await finger.moveBy(
        Offset.zero,
        timeStamp: Duration(milliseconds: ms + held),
      );
    }
    final seen = [(top(t), shown(t))];
    await finger.up(timeStamp: Duration(milliseconds: ms + held + 1));
    for (var i = 0; i < 60 && pane.evaluate().isNotEmpty; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (pane.evaluate().isNotEmpty) seen.add((top(t), shown(t)));
    }
    return seen;
  }

  for (final (name, from, by, ms, held) in [
    ('a flick from the full height', 1, 460.0, 300, 0),
    ('a slow pull from the full height', 1, 760.0, 600, 400),
    ('a flick from half', 0, 300.0, 200, 0),
  ]) {
    testWidgets('$name takes it away from where it is, as it is', (t) async {
      await show(t, const [.5, 1]);
      if (from == 1) {
        await grab(t);
        await t.pumpAndSettle();
        expect(shown(t), 1);
      }
      final seen = await pulled(t, by, ms, held: held);
      expect(open, isFalse);
      expect(pane, findsNothing);
      for (var i = 1; i < seen.length; i++) {
        expect(seen[i].$1, greaterThanOrEqualTo(seen[i - 1].$1), reason: '$i');
        expect(seen[i].$2, lessThanOrEqualTo(seen[i - 1].$2), reason: '$i');
      }
      // At the speed of the finger, from the frame after the next.
      if (held == 0) {
        expect(seen[3].$1 - seen[2].$1, greaterThan(by / ms * 16 * .9));
      }
    });
  }

  testWidgets('it comes and goes as opaque as it has come of the way', (
    t,
  ) async {
    height = 1;
    await show(t, const [.5, 1]);
    final high = top(t);
    expect(shown(t), 1);
    Future<void> goes({required bool on}) async {
      open = on;
      await t.pumpWidget(page(const [.5, 1]));
      var between = 0;
      for (var i = 0; i < 40 && (i < 3 || pane.evaluate().isNotEmpty); i++) {
        await t.pump(const Duration(milliseconds: 16));
        if (pane.evaluate().isEmpty) continue;
        final share = (956 - top(t)) / (956 - high);
        if (share < .05) continue;
        if (share < .9) between++;
        // Out of sight it lies its margin and its shadow below the foot.
        expect(shown(t), closeTo(share, .08), reason: '$on, $i');
      }
      expect(between, greaterThan(3));
      await t.pumpAndSettle();
    }

    await goes(on: false);
    expect(pane, findsNothing);
    await goes(on: true);
    expect(shown(t), 1);
  });

  testWidgets('sent on to another height on its way, it fades on from there', (
    t,
  ) async {
    height = 1;
    await show(t, const [240, .5, 1]);
    height = .5;
    await t.pumpWidget(page(const [240, .5, 1]));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    final was = shown(t);
    expect(was, inExclusiveRange(.2, .9));
    height = 240;
    await t.pumpWidget(page(const [240, .5, 1]));
    expect(shown(t), closeTo(was, .03));
    await t.pumpAndSettle();
    expect(shown(t), 0);
  });

  testWidgets('pulled away and not closed, it goes back up as it was', (
    t,
  ) async {
    await show(t, const [.5, 1]);
    await grab(t);
    await t.pumpAndSettle();
    final high = top(t);
    keeps = true;
    await pulled(t, 460, 300);
    await t.pumpAndSettle();
    expect(top(t), high);
    expect(shown(t), 1);
  });

  testWidgets('when nothing may move it is opaque at once', (t) async {
    await show(t, const [.5, 1], still: true);
    await grab(t);
    await t.pump();
    expect(shown(t), 1);
    expect(sheet(t), const Rect.fromLTRB(0, 62, 440, 956));
  });

  testWidgets('a card on a wider screen stays glass', (t) async {
    await show(t, const [.5, 1], size: const Size(1024, 768));
    expect(opaque(t), isNull);
    expect(sheet(t).width, lessThan(1024));
  });

  // Apple's (iPhone 16e, iOS 27.2): Filters, a Form, on a sheet of medium and large over a page with its bar.
  group('large over a page with no status bar, and under a grouped list', () {
    Widget bare({
      bool grouped = false,
      bool dark = false,
      bool still = false,
    }) => MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        platformBrightness: dark ? Brightness.dark : Brightness.light,
        disableAnimations: still,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: Overlay.wrap(
            child: GlassSheet(
              open: true,
              onOpenChanged: (_) {},
              heights: const [.532, 1],
              grouped: grouped,
              content: (context) => const SizedBox.expand(),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    Future<void> showBare(
      WidgetTester t, {
      bool grouped = false,
      bool dark = false,
      bool still = false,
    }) async {
      t.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(bare(grouped: grouped, dark: dark, still: still));
      await t.pumpAndSettle();
    }

    // Every colour drawn over its glass, in order.
    List<Color> drawn(WidgetTester t) {
      final seen = <Color>[];
      expect(
        t.renderObject(fill),
        paints..everything((method, args) {
          if (method == #drawPath) seen.add((args[1] as Paint).color);
          return true;
        }),
      );
      return seen;
    }

    // The grouped colour, drawn last over the sheet's own (light: 242, 242, 247 over white).
    double ground(WidgetTester t) =>
        drawn(t)
            .where((c) => c.toARGB32() & 0xFFFFFF == 0xF2F2F7)
            .lastOrNull
            ?.a ??
        0;

    testWidgets(
      'with no status bar the full height reaches where a navigation bar\'s buttons start, over the page\'s bar',
      (t) async {
        await showBare(t);
        // Medium as it was: 0.532 of the room from the top of the screen, less 8 above and below.
        expect(
          sheet(t),
          rectMoreOrLessEquals(
            const Rect.fromLTRB(8, 844 - 8 - .532 * (844 - 16), 382, 836),
            epsilon: .01,
          ),
        );
        await grab(t);
        await t.pumpAndSettle();
        // Apple's: as wide as the screen from the safe area's top; here, with none, from the bar's.
        expect(
          sheet(t),
          const Rect.fromLTRB(0, GlassNavigationBar.bareTop, 390, 844),
        );
      },
    );

    testWidgets(
      'under a grouped list it turns the grouped page colour at once on its way up, and fades that out in 340 ms on its way down',
      (t) async {
        await showBare(t, grouped: true);
        expect(ground(t), 0, reason: 'glass at medium');
        await grab(t);
        await t.pump();
        await t.pump(frame);
        expect(
          top(t),
          lessThan(844 - 8 - .532 * (844 - 16) - .5),
          reason: 'it has set off',
        );
        expect(
          ground(t),
          1,
          reason: 'the colour from the first frame it moves',
        );
        await t.pumpAndSettle();
        expect(drawn(t).map((c) => c.toARGB32()), [0xFFFFFFFF, 0xFFF2F2F7]);
        await grab(t);
        await t.pump();
        final shown = <double>[];
        for (var i = 0; i < 26; i++) {
          await t.pump(frame);
          shown.add(ground(t));
        }
        // Linearly over 20.4 frames, from the frame it sets off.
        final from = shown.indexWhere((s) => s < 1);
        for (final i in [3, 8, 14]) {
          expect(
            shown[from + i],
            closeTo(1 - (i + 1) / 60 / .34, .04),
            reason: 'frame $i',
          );
        }
        expect(shown.last, 0);
        // In the dark: 28, 28, 30, the grouped page's on a sheet.
        await t.pumpWidget(const SizedBox());
        await showBare(t, grouped: true, dark: true);
        await grab(t);
        await t.pumpAndSettle();
        expect(drawn(t).map((c) => c.toARGB32()), [0xFF1C1C1E, 0xFF1C1C1E]);
      },
    );

    testWidgets(
      'plain content keeps the sheet\'s own white, as far as it has come, and no grouped colour',
      (t) async {
        await showBare(t);
        await grab(t);
        await t.pumpAndSettle();
        expect(drawn(t).map((c) => c.toARGB32()), [0xFFFFFFFF]);
      },
    );

    testWidgets(
      'a finger that takes it up across the middle turns the grouped colour on at once',
      (t) async {
        await showBare(t, grouped: true);
        final g = await t.startGesture(Offset(195, top(t) + 200));
        var turned = false;
        for (var i = 0; i < 200 && !turned; i++) {
          await g.moveBy(const Offset(0, -3));
          await t.pump(frame);
          turned = ground(t) > 0;
        }
        expect(turned, isTrue);
        expect(ground(t), 1);
        await g.up();
        await t.pumpAndSettle();
      },
    );

    testWidgets('when nothing may move it turns at once both ways', (t) async {
      await showBare(t, grouped: true, still: true);
      await grab(t);
      await t.pump();
      expect(ground(t), 1);
      await grab(t);
      await t.pump();
      expect(ground(t), 0);
    });

    testWidgets(
      'a card on a sheet is a step lighter in the dark, so that it stands out at the full height',
      (t) async {
        t.view
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        for (final (dark, want) in [(false, 0xFFFFFFFF), (true, 0xFF2C2C2E)]) {
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: const Size(390, 844),
                platformBrightness: dark ? Brightness.dark : Brightness.light,
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: GlassScope(
                  child: Overlay.wrap(
                    child: GlassSheet(
                      open: true,
                      heights: const [.532, 1],
                      grouped: true,
                      content: (context) => ListView(
                        children: const [
                          GlassListSection(
                            children: [
                              GlassListRow(title: Text('Open studio')),
                            ],
                          ),
                        ],
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          await grab(t);
          await t.pumpAndSettle();
          final card = t.widget(
            find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Card'),
          );
          expect(
            ((card as dynamic).color as Color).toARGB32(),
            want,
            reason: dark ? 'dark' : 'light',
          );
        }
      },
    );
  });
}
