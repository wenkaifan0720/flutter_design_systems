import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A part painted while wholly outside its page, as in a list taller than the screen, draws without a capture.
Future<void> off(WidgetTester t, Widget part) async {
  await ready(t, size: const Size(400, 800));
  await t.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: ColoredBox(
          color: const Color(0xFFF2F2F7),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(top: 1200, left: 20, width: 300, child: part),
            ],
          ),
        ),
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 500));
  expect(t.takeException(), isNull);
}

void main() {
  testWidgets(
    'segments below the page',
    (t) => off(
      t,
      GlassSegmentedControl<int>(
        value: 0,
        onChanged: (_) {},
        children: const {0: Text('A'), 1: Text('B')},
      ),
    ),
  );
  testWidgets(
    'tab bar below the page',
    (t) => off(
      t,
      GlassTabBar(
        tabs: const [
          GlassTab(label: 'A'),
          GlassTab(label: 'B'),
        ],
        index: 0,
        onChanged: (_) {},
      ),
    ),
  );
  testWidgets(
    'tab strip below the page',
    (t) => off(
      t,
      GlassTabBar.strip(
        tabs: const [
          GlassTab(label: 'A'),
          GlassTab(label: 'B'),
        ],
        index: 0,
        onChanged: (_) {},
      ),
    ),
  );
  testWidgets(
    'switch below the page',
    (t) => off(t, GlassSwitch(value: true, onChanged: (_) {})),
  );
  testWidgets(
    'slider below the page',
    (t) => off(t, GlassSlider(value: .5, onChanged: (_) {})),
  );
  testWidgets(
    'glass below the page',
    (t) => off(t, const Glass(child: SizedBox(width: 100, height: 40))),
  );

  // Glass a pixel at a time across both edges, also clipped as a photo stage clips it, so that some of it lies on a strip of no thickness.
  testWidgets('glass across the edges of its page', (t) async {
    await ready(t, size: const Size(1200, 2400));
    t.view.devicePixelRatio = 3;
    Widget parts() => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassTabBar(
          tabs: const [
            GlassTab(label: 'A'),
            GlassTab(label: 'B'),
          ],
          index: 0,
          onChanged: (_) {},
        ),
        const Glass(child: SizedBox(width: 100, height: 40)),
        const ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          child: SizedBox(
            height: 30,
            child: Glass(child: SizedBox(width: 160, height: 60)),
          ),
        ),
      ],
    );
    for (var i = -150; i <= 150; i++) {
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(
            child: ColoredBox(
              color: const Color(0xFFF2F2F7),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 800 + i / 3,
                    left: 20,
                    width: 300,
                    child: parts(),
                  ),
                  Positioned(
                    bottom: 800 + i / 3,
                    left: 20,
                    width: 300,
                    child: parts(),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: 'at ${i / 3}');
    }
  });
}
