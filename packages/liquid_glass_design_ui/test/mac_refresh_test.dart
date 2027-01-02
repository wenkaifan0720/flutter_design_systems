import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A refresh with a Mac's sizes, as SwiftUI's on macOS 27.3: two fingers bring the list along for 69 points, from there by .07 of their way; 105 down it
// refreshes, with the fingers still there, and rests 65 down.
void main() {
  SceneBinding.instance;
  late ScrollController list;
  late List<Completer<void>> runs;
  final refresher = GlobalKey<GlassRefreshControlState>();
  const at = Offset(450, 300);
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  setUp(() {
    list = ScrollController();
    runs = [];
  });
  tearDown(() => list.dispose());

  Future<void> page(
    WidgetTester t, {
    GlassDevice device = GlassDevice.desktop,
    ScrollController? across,
    ScrollController? inside,
  }) async {
    await ready(t, size: const Size(900, 600));
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: GlassRefreshControl(
          key: refresher,
          onRefresh: () {
            runs.add(Completer());
            return runs.last.future;
          },
          child: ListView(
            controller: list,
            children: [
              if (across != null)
                SizedBox(
                  height: 400,
                  child: ListView(
                    controller: across,
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (var i = 0; i < 20; i++)
                        SizedBox(width: 200, child: Text('across $i')),
                    ],
                  ),
                ),
              if (inside != null)
                SizedBox(
                  height: 400,
                  child: ListView(
                    controller: inside,
                    children: [
                      for (var i = 0; i < 40; i++)
                        SizedBox(height: 40, child: Text('inside $i')),
                    ],
                  ),
                ),
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('$i')),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Two fingers that go [way] in steps of 20; [tell] has each step.
  Future<TestGesture> fingers(
    WidgetTester t,
    Offset way, {
    void Function(double way)? tell,
  }) async {
    final hand = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await hand.panZoomStart(at);
    for (var gone = 20.0; gone <= way.distance; gone += 20) {
      await hand.panZoomUpdate(at, pan: way / way.distance * gone);
      await t.pump(const Duration(milliseconds: 16));
      tell?.call(gone);
    }
    return hand;
  }

  // While it refreshes the spinner turns, so nothing settles.
  Future<void> rest(WidgetTester t) async {
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('pulled far enough it refreshes', (t) async {
    await page(t);
    double? firedAt;
    final hand = await fingers(
      t,
      const Offset(0, 800),
      tell: (way) {
        final down = -list.offset;
        if (way <= 60) expect(down, inInclusiveRange(way - 20, way));
        if (way == 400) expect(down, inInclusiveRange(89, 94));
        if (runs.isNotEmpty) firedAt ??= down;
      },
    );
    expect(firedAt, inInclusiveRange(105, 107));
    await hand.panZoomEnd();
    await rest(t);
    expect(list.offset, moreOrLessEquals(-65, epsilon: .1));
    runs.single.complete();
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 140));
    expect(list.offset, moreOrLessEquals(-32.5, epsilon: 3));
    await t.pump(const Duration(milliseconds: 160));
    expect(list.offset, 0);
    await t.pumpAndSettle();
    expect(list.offset, 0);
  }, variant: mac);

  // How light the ring is [from] its middle, for each of its spokes clockwise from the top one; a white page is 255.
  Future<List<double>> ring(WidgetTester t, double from) async {
    final seen = await see(t);
    return [
      for (var i = 0; i < 8; i++)
        seen.at(
          const Offset(450, 32.5) +
              Offset.fromDirection((i - 2) * math.pi / 4, from),
        ),
    ];
  }

  testWidgets('its ring is darkest in front, and goes up with the list', (
    t,
  ) async {
    await page(t);
    await (await fingers(t, const Offset(0, 800))).panZoomEnd();
    await rest(t);
    await rest(t);
    final spokes = await ring(t, 8.5);
    final front = spokes.indexOf(spokes.reduce(math.min));
    final ahead = [for (var i = 0; i < 8; i++) spokes[(front + i) % 8]];
    expect(ahead, [...ahead]..sort());
    expect(ahead.first, moreOrLessEquals(115, epsilon: 6));
    expect(ahead.last, moreOrLessEquals(191, epsilon: 6));
    runs.single.complete();
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    for (final spoke in await ring(t, 5.1)) {
      expect(spoke, inInclusiveRange(160, 222));
    }
    for (final beyond in await ring(t, 9)) {
      expect(beyond, greaterThan(250));
    }
    await t.pumpAndSettle();
  }, variant: mac);

  testWidgets('fingers take the list on its way up', (t) async {
    await page(t);
    await (await fingers(t, const Offset(0, 800))).panZoomEnd();
    await rest(t);
    runs.single.complete();
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    final hand = await fingers(t, const Offset(0, 60));
    final held = list.offset;
    expect(held, lessThan(-40));
    await t.pump(const Duration(milliseconds: 400));
    expect(list.offset, held);
    await hand.panZoomEnd();
    await t.pumpAndSettle();
    expect(list.offset, 0);
    expect(runs, hasLength(1));
  }, variant: mac);

  testWidgets('less, or thrown, it goes back', (t) async {
    await page(t);
    await (await fingers(t, const Offset(0, 400))).panZoomEnd();
    // Half of the way in .05 s, there within .4.
    await t.pump();
    final from = list.offset;
    await t.pump(const Duration(milliseconds: 50));
    expect(list.offset / from, moreOrLessEquals(.5, epsilon: .02));
    await t.pump(const Duration(milliseconds: 100));
    expect(list.offset / from, moreOrLessEquals(.126, epsilon: .02));
    await t.pump(const Duration(milliseconds: 300));
    expect(list.offset, 0);
    await t.pumpAndSettle();
    expect(list.offset, 0);
    final hand = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await hand.panZoomStart(at);
    for (var i = 1; i < 5; i++) {
      await hand.panZoomUpdate(
        at,
        pan: Offset(0, 40.0 * i),
        timeStamp: Duration(milliseconds: 16 * i),
      );
      await t.pump(const Duration(milliseconds: 16));
    }
    await hand.panZoomEnd(timeStamp: const Duration(milliseconds: 70));
    await t.pumpAndSettle();
    expect(list.offset, 0);
    expect(runs, isEmpty);
  }, variant: mac);

  testWidgets('a finger on a touch screen pulls it far, and comes back', (
    t,
  ) async {
    await page(t);
    final hand = await t.startGesture(at);
    for (var i = 1; i <= 10; i++) {
      await hand.moveBy(const Offset(0, 10));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(list.offset, inInclusiveRange(-90, -35));
    expect(runs, isEmpty);
    for (var i = 1; i <= 30; i++) {
      await hand.moveBy(const Offset(0, 10));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(list.offset, lessThan(-110));
    expect(runs, hasLength(1));
    await hand.up();
    await rest(t);
    expect(list.offset, moreOrLessEquals(-65, epsilon: .1));
    runs.single.complete();
    await t.pumpAndSettle();
    expect(list.offset, 0);
  }, variant: mac);

  testWidgets('a wheel stops at the top', (t) async {
    await page(t);
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await t.sendEventToBinding(mouse.hover(at));
    for (var i = 0; i < 20; i++) {
      await t.sendEventToBinding(mouse.scroll(const Offset(0, -100)));
      await t.pump(const Duration(milliseconds: 16));
      expect(list.offset, 0);
    }
    expect(runs, isEmpty);
  }, variant: mac);

  testWidgets('a list across the page in it, and the foot, give a little', (
    t,
  ) async {
    final across = ScrollController();
    addTearDown(across.dispose);
    await page(t, across: across);
    var hand = await fingers(t, const Offset(400, 0));
    expect(-across.offset, inInclusiveRange(26, 28.1));
    await hand.panZoomEnd();
    await t.pumpAndSettle();
    // The foot is a guess until the last rows are there.
    list.jumpTo(list.position.maxScrollExtent);
    await t.pumpAndSettle();
    hand = await fingers(t, const Offset(0, -400));
    expect(
      list.offset - list.position.maxScrollExtent,
      inInclusiveRange(26, 28.1),
    );
    await hand.panZoomEnd();
    await t.pumpAndSettle();
    expect(runs, isEmpty);
  }, variant: mac);

  testWidgets('a list in the page in it gives a little and starts nothing', (
    t,
  ) async {
    final inside = ScrollController();
    addTearDown(inside.dispose);
    await page(t, inside: inside);
    final hand = await fingers(t, const Offset(0, 800));
    expect(-inside.offset, inInclusiveRange(54, 56.1));
    expect(list.offset, 0);
    await hand.panZoomEnd();
    await t.pumpAndSettle();
    expect(inside.offset, 0);
    expect(runs, isEmpty);
  }, variant: mac);

  testWidgets('started by a button it rests at the same place', (t) async {
    await page(t);
    unawaited(refresher.currentState!.refresh());
    await rest(t);
    expect(list.offset, moreOrLessEquals(-65, epsilon: .1));
    runs.single.complete();
    await t.pumpAndSettle();
  }, variant: mac);

  testWidgets("with an iPad's sizes as on an iPad", (t) async {
    await page(t, device: GlassDevice.mobile);
    final hand = await fingers(t, const Offset(0, 400));
    expect(runs, hasLength(1));
    await hand.panZoomEnd();
    await rest(t);
    expect(list.offset, moreOrLessEquals(-60, epsilon: .1));
    runs.single.complete();
    await t.pumpAndSettle();
  }, variant: mac);
}
