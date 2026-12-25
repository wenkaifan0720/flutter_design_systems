import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// When a tab bar that shrinks on scroll comes back whole at the top of its page: as Apple Music's, only if the page gets there at speed.
void main() {
  SceneBinding.instance;
  const size = Size(402, 874);
  late ScrollController page;
  late GlassAccessoryPlace place;
  var clock = Duration.zero;
  setUp(() {
    page = ScrollController();
    clock = Duration.zero;
  });
  tearDown(() => page.dispose());

  Widget app() => stage(
    SizedBox.fromSize(
      size: size,
      child: Stack(
        children: [
          ListView.builder(
            controller: page,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            itemCount: 80,
            itemBuilder: (context, i) =>
                SizedBox(height: 68, child: Text('Track ${i + 1}')),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassTabBar(
              index: 0,
              onChanged: (_) {},
              controller: page,
              shrinksOnScroll: true,
              search: const GlassSearchTab(),
              accessory: Builder(
                builder: (context) {
                  place = GlassTabBar.accessoryPlaceOf(context);
                  return const SizedBox(height: 48, child: Text('Now playing'));
                },
              ),
              tabs: const [
                GlassTab(label: 'Listen', icon: SizedBox.square(dimension: 24)),
                GlassTab(label: 'Browse', icon: SizedBox.square(dimension: 24)),
                GlassTab(
                  label: 'Library',
                  icon: SizedBox.square(dimension: 24),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    size: size,
  );

  const frame = Duration(microseconds: 16667);
  // A finger drags [by] points down the screen at a steady [speed] points a second, is held still for [hold], then lifts.
  Future<void> drag(
    WidgetTester t,
    double by,
    double speed, {
    Duration hold = Duration.zero,
  }) async {
    final finger = await t.createGesture();
    await finger.down(const Offset(200, 300), timeStamp: clock);
    final step = speed / 60 * by.sign;
    for (var gone = 0.0; gone.abs() < by.abs(); gone += step) {
      clock += frame;
      await finger.moveBy(Offset(0, step), timeStamp: clock);
      await t.pump(frame);
    }
    for (var held = Duration.zero; held < hold; held += frame) {
      clock += frame;
      await t.pump(frame);
    }
    await finger.up(timeStamp: clock);
    await t.pumpAndSettle();
  }

  // Small, 300 points down the page.
  Future<void> down(WidgetTester t) async {
    await t.pumpWidget(app());
    await drag(t, -380, 300);
    page.jumpTo(300);
    await t.pumpAndSettle();
    expect(place, GlassAccessoryPlace.inline, reason: 'it shrank');
  }

  const still = Duration(milliseconds: 300);

  testWidgets(
    'scrolled up to the top slowly it stays small, and the circle opens it',
    (t) async {
      await down(t);
      await drag(t, 340, 200, hold: still);
      expect(page.offset, 0);
      expect(place, GlassAccessoryPlace.inline);
      final reader = t.ensureSemantics();
      await t.tap(find.bySemanticsLabel('Listen').hitTestable().first);
      await t.pumpAndSettle();
      expect(place, GlassAccessoryPlace.above);
      reader.dispose();
    },
  );

  testWidgets(
    'got to the top at speed it comes back once the finger lifts, however still it was held',
    (t) async {
      await down(t);
      await drag(t, 330, 400, hold: still);
      expect(place, GlassAccessoryPlace.inline, reason: 'at 400 a second');
      page.jumpTo(300);
      await t.pumpAndSettle();
      final finger = await t.createGesture();
      await finger.down(const Offset(200, 300), timeStamp: clock);
      for (var gone = 0.0; gone < 330; gone += 800 / 60) {
        clock += frame;
        await finger.moveBy(const Offset(0, 800 / 60), timeStamp: clock);
        await t.pump(frame);
      }
      clock += still;
      await t.pump(still);
      expect(
        place,
        GlassAccessoryPlace.inline,
        reason: 'the finger is still down',
      );
      await finger.up(timeStamp: clock);
      await t.pumpAndSettle();
      expect(place, GlassAccessoryPlace.above);
    },
  );

  testWidgets(
    'pulled slowly on past the top it stays small; pulled quickly there, it comes back',
    (t) async {
      await down(t);
      await drag(t, 380, 150);
      expect(page.offset, 0);
      expect(place, GlassAccessoryPlace.inline);
      await drag(t, 300, 1200, hold: still);
      expect(page.offset, 0);
      expect(
        place,
        GlassAccessoryPlace.above,
        reason: 'springing back from far past the top is no scroll down',
      );
    },
  );

  testWidgets(
    'a throw that runs on to the top brings it back, however slowly it gets there',
    (t) async {
      await down(t);
      page.jumpTo(380);
      await t.pumpAndSettle();
      expect(
        place,
        GlassAccessoryPlace.inline,
        reason: 'the app moving the page does not count',
      );
      await t.fling(find.byType(ListView), const Offset(0, 50), 1000);
      // How fast it runs into the top.
      var at = page.offset, speed = 0.0;
      for (var i = 0; i < 300 && page.offset > 0; i++) {
        await t.pump(frame);
        speed = (at - page.offset) / frame.inMicroseconds * 1e6;
        at = page.offset;
      }
      await t.pumpAndSettle();
      expect(page.offset, 0);
      expect(speed, lessThan(450), reason: 'it got there slowly');
      expect(place, GlassAccessoryPlace.above);
    },
  );

  testWidgets(
    'a wheel turned slowly to the top leaves it small; turned quickly, it comes back',
    (t) async {
      await down(t);
      final mouse = TestPointer(9, PointerDeviceKind.mouse);
      await t.sendEventToBinding(
        mouse.hover(const Offset(200, 300), timeStamp: clock),
      );
      Future<void> turn(double by, Duration every, int times) async {
        for (var i = 0; i < times; i++) {
          clock += every;
          await t.sendEventToBinding(
            mouse.scroll(Offset(0, by), timeStamp: clock),
          );
          await t.pump(every);
        }
        await t.pumpAndSettle();
      }

      await turn(-20, const Duration(milliseconds: 200), 16);
      expect(page.offset, 0);
      expect(place, GlassAccessoryPlace.inline);
      page.jumpTo(300);
      await t.pumpAndSettle();
      await turn(-40, frame, 10);
      expect(page.offset, 0);
      expect(place, GlassAccessoryPlace.above);
    },
  );

  testWidgets('the app taking the page to the top makes it whole', (t) async {
    await down(t);
    page.jumpTo(0);
    await t.pumpAndSettle();
    expect(place, GlassAccessoryPlace.above);
  });

  testWidgets(
    "a stall that hands on a slow finger's moves in a bunch leaves it small",
    (t) async {
      await down(t);
      final finger = await t.createGesture();
      await finger.down(const Offset(200, 200), timeStamp: clock);
      // 150 points a second, until the page is near the top.
      for (var gone = 0.0; gone < 280; gone += 2.5) {
        clock += frame;
        await finger.moveBy(const Offset(0, 2.5), timeStamp: clock);
        await t.pump(frame);
      }
      expect(page.offset, greaterThan(0));
      // Nothing for 150 ms, then what the finger did meanwhile all at once, the moves 0 to 0.1 ms apart, on past the top.
      clock += const Duration(milliseconds: 150);
      await t.pump(const Duration(milliseconds: 150));
      for (var i = 0; i < 25; i++) {
        clock += Duration(microseconds: i.isEven ? 0 : 100);
        await finger.moveBy(const Offset(0, 2), timeStamp: clock);
      }
      await t.pump(frame);
      expect(page.offset, lessThanOrEqualTo(0));
      clock += still;
      await t.pump(still);
      await finger.up(timeStamp: clock);
      await t.pumpAndSettle();
      expect(place, GlassAccessoryPlace.inline);
    },
  );
}
