import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A finger that rests on the segments for a moment has taken hold of them, also where it goes on down the page (iOS 27.2: held .4 s, then
// 217 points along and 280 down, the third is chosen and the page stands still). One that goes down at once scrolls the page.
void main() {
  Future<(String, double)> pulled(
    WidgetTester t,
    Duration held,
    Offset way,
  ) async {
    await ready(t);
    final page = ScrollController();
    addTearDown(page.dispose);
    var chosen = 'One';
    await t.pumpWidget(
      GlassApp(
        home: ListView(
          controller: page,
          children: [
            const SizedBox(height: 300),
            StatefulBuilder(
              builder: (context, set) => GlassSegmentedControl<String>(
                value: chosen,
                onChanged: (next) => set(() => chosen = next),
                children: {
                  for (final name in ['One', 'Two', 'Three']) name: Text(name),
                },
              ),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    final finger = await t.startGesture(t.getCenter(find.text('One').first));
    await t.pump(held);
    var at = held;
    for (var i = 1; i <= 30; i++) {
      at += const Duration(milliseconds: 16);
      await finger.moveBy(way / 30, timeStamp: at);
      await t.pump(const Duration(milliseconds: 16));
    }
    final gone = page.offset;
    await finger.up(timeStamp: at);
    await t.pumpAndSettle();
    return (chosen, gone);
  }

  testWidgets('held, it keeps the finger that goes down', (t) async {
    final width = t.view.physicalSize.width / t.view.devicePixelRatio;
    expect(
      await pulled(
        t,
        const Duration(milliseconds: 400),
        Offset(width * .55, -width * .7),
      ),
      ('Three', 0),
    );
  });

  testWidgets('not held, the page scrolls', (t) async {
    final (chosen, gone) = await pulled(
      t,
      const Duration(milliseconds: 50),
      const Offset(60, -200),
    );
    expect(chosen, 'One');
    expect(gone, greaterThan(150));
  });
}
