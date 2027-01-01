@TestOn('browser')
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// An app's own widget test in a browser, where no shader ever comes: flutter test --platform chrome, with --wasm and without.
void main() {
  testWidgets(
    'an app that shows no glass starts without waiting for a shader',
    (t) async {
      await t.runAsync(() => loadGlass().timeout(const Duration(seconds: 10)));
    },
    skip: kIsWasm, // which shows glass
  );

  testWidgets(
    'an app that shows no glass can wait for it in the body of its test',
    (t) async => loadGlass(),
    skip: kIsWasm,
    timeout: const Timeout(Duration(seconds: 20)),
  );

  testWidgets('an app with glass that is seen once leaves no timer behind', (
    t,
  ) async {
    await t.pumpWidget(
      const GlassApp(glassWithoutWasm: true, home: Text('Hello')),
    );
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('one that shows glass waits for its shaders for three seconds', (
    t,
  ) async {
    await t.runAsync(() async {
      final clock = Stopwatch()..start();
      await loadGlass(glassWithoutWasm: true)
          .timeout(const Duration(seconds: 10));
      expect(clock.elapsed.inMilliseconds, inInclusiveRange(2900, 6000));
    });
    await t.pumpWidget(const GlassApp(home: Text('Hello')));
    expect(t.binding.sendFramesToEngine, isTrue, reason: 'and no longer');
  });

  testWidgets('an app with glass comes to rest, and leaves nothing behind', (
    t,
  ) async {
    await t.pumpWidget(
      const GlassApp(
        glassWithoutWasm: true,
        home: Center(child: Glass(child: SizedBox(width: 200, height: 80))),
      ),
    );
    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pumpAndSettle();
    expect(find.byType(Glass), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  // Where its tabs are cut, as it gets small or holds an accessory. Skia runs round the lens the other way than round the bar.
  testWidgets('a tab bar hears a finger that lands on its lens', (t) async {
    var index = 0;
    await t.pumpWidget(
      GlassApp(
        home: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (context, setState) => GlassTabBar(
                index: index,
                onChanged: (i) => setState(() => index = i),
                accessory: const Center(child: Text('Now playing')),
                tabs: [
                  for (var i = 0; i < 4; i++)
                    GlassTab(
                      label: 'Tab $i',
                      icon: const SizedBox.square(dimension: 24),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Offset tab(int i) => t.getCenter(find.text('Tab $i').first);
    Future<void> slide(int from, int to) async {
      final finger = await t.startGesture(tab(from)), way = tab(to) - tab(from);
      for (var i = 0; i < 20; i++) {
        await finger.moveBy(way / 20);
        await t.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await t.pumpAndSettle();
    }

    await slide(0, 2);
    expect(index, 2);
    // At rest there again.
    await slide(2, 1);
    expect(index, 1);
    // And back at once, while it is still on its way.
    await t.tapAt(tab(2));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(index, 2);
    await t.tapAt(tab(1));
    await t.pumpAndSettle();
    expect(index, 1);
  });
}
