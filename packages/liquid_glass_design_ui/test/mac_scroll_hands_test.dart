import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Two fingers on a trackpad with a Mac's sizes: a list thrown, caught and thrown again, and one way at a time where one list lies in another. And the
// motion the person asks for, changed while the app is open.
void main() {
  SceneBinding.instance;
  const size = Size(900, 600), at = Offset(450, 300);
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Future<void> page(WidgetTester t, Widget home) async {
    await ready(t, size: size);
    await t.pumpWidget(GlassApp(device: GlassDevice.desktop, home: home));
    await t.pumpAndSettle();
  }

  // Two fingers that go by [step] five times within .08 s, and let go.
  Future<void> thrown(WidgetTester t, Offset step) async {
    final hand = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await hand.panZoomStart(at);
    for (var i = 1; i <= 5; i++) {
      await hand.panZoomUpdate(
        at,
        pan: step * i.toDouble(),
        timeStamp: Duration(milliseconds: 16 * i),
      );
      await t.pump(const Duration(milliseconds: 16));
    }
    await hand.panZoomEnd(timeStamp: const Duration(milliseconds: 84));
    await t.pump(const Duration(milliseconds: 16));
  }

  testWidgets('a list thrown, caught by two fingers, and thrown again', (
    t,
  ) async {
    final list = ScrollController();
    addTearDown(list.dispose);
    await page(
      t,
      ListView(
        controller: list,
        children: [
          for (var i = 0; i < 400; i++) SizedBox(height: 40, child: Text('$i')),
        ],
      ),
    );
    await thrown(t, const Offset(0, -30));
    final left = list.offset;
    await t.pump(const Duration(milliseconds: 200));
    expect(list.offset, greaterThan(left + 50), reason: 'it goes on');
    final hand = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await hand.panZoomStart(at);
    await t.pump(const Duration(milliseconds: 16));
    final caught = list.offset;
    await t.pump(const Duration(milliseconds: 500));
    expect(list.offset, moreOrLessEquals(caught, epsilon: 1));
    await hand.panZoomEnd();
    await t.pumpAndSettle();
    expect(list.offset, moreOrLessEquals(caught, epsilon: 1));
    await thrown(t, const Offset(0, -30));
    await t.pumpAndSettle();
    expect(list.offset, greaterThan(caught + 200));
  }, variant: mac);

  testWidgets(
    'fingers that go down and a little to the side move the page alone',
    (t) async {
      final down = ScrollController(), across = ScrollController();
      addTearDown(down.dispose);
      addTearDown(across.dispose);
      await page(
        t,
        ListView(
          controller: down,
          children: [
            SizedBox(
              height: 500,
              child: ListView(
                controller: across,
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(width: 200, child: Text('across $i')),
                ],
              ),
            ),
            for (var i = 0; i < 40; i++)
              SizedBox(height: 40, child: Text('$i')),
          ],
        ),
      );
      Future<void> go(Offset way) async {
        final hand = await t.createGesture(kind: PointerDeviceKind.trackpad);
        await hand.panZoomStart(at);
        for (var i = 1; i <= 10; i++) {
          await hand.panZoomUpdate(at, pan: way * (i / 10));
          await t.pump(const Duration(milliseconds: 16));
        }
        await t.pump(const Duration(milliseconds: 300));
        await hand.panZoomEnd();
        await t.pumpAndSettle();
      }

      await go(const Offset(-80, -200));
      expect(down.offset, greaterThan(150));
      expect(across.offset, 0);
      down.jumpTo(0);
      await t.pump();
      await go(const Offset(-200, -80));
      expect(across.offset, greaterThan(150));
      expect(down.offset, 0);
    },
    variant: mac,
  );

  testWidgets('less motion asked for while the app is open', (t) async {
    var open = false;
    late StateSetter change;
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await page(
      t,
      StatefulBuilder(
        builder: (context, set) {
          change = set;
          return GlassSheet(
            open: open,
            semanticLabel: 'Trees',
            onOpenChanged: (_) {},
            content: (context) =>
                const SizedBox(width: 300, height: 200, child: Text('Oak')),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
    Future<List<double>> comes() async {
      change(() => open = true);
      await t.pump();
      final tops = <double>[];
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 32));
        tops.add(t.getRect(find.text('Oak')).top);
      }
      await t.pumpAndSettle();
      tops.add(t.getRect(find.text('Oak')).top);
      change(() => open = false);
      await t.pumpAndSettle();
      return tops;
    }

    final moves = await comes();
    expect(moves.first, lessThan(moves.last - 20));
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(
          reduceMotion: true,
          disableAnimations: true,
        );
    await t.pump();
    expect((await comes()).toSet(), hasLength(1), reason: 'it only fades');
    t.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await t.pump();
    expect(await comes(), moves);
  });
}
