import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;

import 'scene.dart';

// A part that moves repaints only itself: glass elsewhere on the page, which doesn't see it, is not captured again on every frame of its
// motion. Each part is counted with still glass far above it and without: the glass costs at most two captures more, as the part's look
// changes when its motion starts and when it ends.
void main() {
  SceneBinding.instance;

  Widget page(Widget part, {required bool far}) => GlassApp(
    debugShowCheckedModeBanner: false,
    home: Stack(
      children: [
        Positioned(left: 40, top: 300, width: 360, child: part),
        if (far)
          const Positioned(
            left: 20,
            top: 60,
            width: 300,
            height: 60,
            child: Glass(child: SizedBox.expand()),
          ),
      ],
    ),
  );

  // Captures over 40 frames after [go], with glass far away and without.
  Future<(int, int)> count(
    WidgetTester t,
    Widget Function(ValueNotifier<int> v) part,
    Future<void> Function(WidgetTester t, ValueNotifier<int> v) go,
  ) async {
    final out = <int>[];
    for (final far in [true, false]) {
      await ready(t, size: const Size(440, 600));
      await t.pumpWidget(const SizedBox());
      final v = ValueNotifier(0);
      await t.pumpWidget(page(part(v), far: far));
      await t.pumpAndSettle();
      final before = PageLayer.captures;
      await go(t, v);
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      out.add(PageLayer.captures - before);
      await t.pumpAndSettle();
    }
    return (out[0], out[1]);
  }

  Widget held(ValueNotifier<int> v, Widget Function(int value) build) =>
      ValueListenableBuilder<int>(
        valueListenable: v,
        builder: (context, x, _) => build(x),
      );
  Future<void> next(WidgetTester t, ValueNotifier<int> v) async => v.value = 2;

  final parts =
      <
        String,
        (
          Widget Function(ValueNotifier<int>),
          Future<void> Function(WidgetTester, ValueNotifier<int>),
        )
      >{
        'a switch turning on': (
          (v) => held(v, (x) => GlassSwitch(value: x > 0, onChanged: (_) {})),
          next,
        ),
        'a segmented control choosing another': (
          (v) => held(
            v,
            (x) => GlassSegmentedControl<int>(
              value: x,
              onChanged: (_) {},
              children: const {
                0: Text('Day'),
                1: Text('Week'),
                2: Text('Month'),
              },
            ),
          ),
          next,
        ),
        'page dots going to another page': (
          (v) => held(
            v,
            (x) => GlassPageDots(count: 5, index: x, onChanged: (_) {}),
          ),
          next,
        ),
        'a slider following a finger': (
          (v) =>
              held(v, (x) => GlassSlider(value: .2 + x / 4, onChanged: (_) {})),
          (t, v) async {
            final box = t.getRect(find.byType(GlassSlider)),
                g = await t.startGesture(
                  Offset(box.left + 14 + (box.width - 28) * .2, box.center.dy),
                );
            for (var i = 0; i < 20; i++) {
              await g.moveBy(const Offset(8, 0));
              await t.pump(const Duration(milliseconds: 16));
            }
            await g.up();
          },
        ),
        'a range slider following a finger': (
          (v) => held(
            v,
            (x) => GlassRangeSlider(
              values: const RawRangeValues(.2, .8),
              onChanged: (_) {},
            ),
          ),
          (t, v) async {
            final box = t.getRect(find.byType(GlassRangeSlider)),
                g = await t.startGesture(
                  Offset(box.left + 14 + (box.width - 28) * .2, box.center.dy),
                );
            for (var i = 0; i < 20; i++) {
              await g.moveBy(const Offset(4, 0));
              await t.pump(const Duration(milliseconds: 16));
            }
            await g.up();
          },
        ),
        'a disclosure opening': (
          (v) => const GlassDisclosure(
            title: Text('More'),
            children: [Text('One'), Text('Two'), Text('Three')],
          ),
          (t, v) => t.tap(find.text('More')),
        ),
      };
  for (final MapEntry(key: name, value: (part, go)) in parts.entries) {
    testWidgets('$name leaves glass elsewhere as it is', (t) async {
      final (far, alone) = await count(t, part, go);
      expect(
        far - alone,
        lessThanOrEqualTo(2),
        reason: 'with glass far away $far captures, without $alone',
      );
    });
  }
}
