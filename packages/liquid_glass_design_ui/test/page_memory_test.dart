import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A page keeps how each layer was drawn, to draw it again for glass. That must not hold the frames before: a page that scrolled kept every one.
void main() {
  SceneBinding.instance;

  testWidgets('a page that moves lets go of the frames before', (t) async {
    await t.runAsync(loadGlass);
    final page = ScrollController();
    addTearDown(page.dispose);
    await t.pumpWidget(
      GlassApp(
        home: Stack(
          children: [
            ListView.builder(
              controller: page,
              itemExtent: 60,
              itemBuilder: (context, i) => Text('Row $i'),
            ),
            const Center(child: Glass(child: SizedBox(width: 120, height: 48))),
          ],
        ),
      ),
    );
    final before = <WeakReference<ui.EngineLayer>>[];
    for (var i = 1; i <= 12; i++) {
      page.jumpTo(i * 7);
      await t.pump(const Duration(milliseconds: 16));
      if (i > 4) continue;
      for (final layer in t.layers.whereType<OffsetLayer>()) {
        // ignore: invalid_use_of_protected_member
        if (layer.engineLayer case final it?) before.add(WeakReference(it));
      }
    }
    expect(before, isNotEmpty);
    int held() => before.where((it) => it.target != null).length;
    // The layers that never changed since are the page's still.
    final still = {
      for (final layer in t.layers.whereType<OffsetLayer>())
        // ignore: invalid_use_of_protected_member
        layer.engineLayer,
    };
    int late() => before
        .where((it) => it.target != null && !still.contains(it.target))
        .length;
    await t.runAsync(() async {
      for (var i = 0; i < 100 && late() > 0; i++) {
        // Room asked for until the memory is cleaned up.
        for (var n = 0; n < 40; n++) {
          Uint8List(1 << 20)[n] = n;
        }
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
    });
    expect(late(), 0, reason: '${held()} of ${before.length} are held');
  });

  testWidgets(
    'glass that sways over a page at rest keeps no picture of where it was',
    (t) async {
      await t.runAsync(loadGlass);
      final at = ValueNotifier(Offset.zero), alive = <ui.Image>{};
      addTearDown(at.dispose);
      final created = ui.Image.onCreate, disposed = ui.Image.onDispose;
      ui.Image.onCreate = (image) {
        alive.add(image);
        created?.call(image);
      };
      ui.Image.onDispose = (image) {
        alive.remove(image);
        disposed?.call(image);
      };
      addTearDown(() {
        ui.Image.onCreate = created;
        ui.Image.onDispose = disposed;
      });
      await t.pumpWidget(
        GlassApp(
          home: Stack(
            children: [
              RepaintBoundary(
                child: Column(
                  children: [for (var i = 0; i < 12; i++) Text('Row $i')],
                ),
              ),
              Center(
                child: ValueListenableBuilder(
                  valueListenable: at,
                  builder: (context, offset, child) =>
                      Transform.translate(offset: offset, child: child),
                  child: const Glass(child: SizedBox(width: 44, height: 44)),
                ),
              ),
            ],
          ),
        ),
      );
      Future<int> sway(int frames, double turn) async {
        for (var i = 0; i < frames; i++) {
          at.value = Offset(
            2 * math.sin(i * turn),
            2 * math.cos(i * turn * .7),
          );
          await t.pump(const Duration(milliseconds: 16));
        }
        return alive.length;
      }

      final first = await sway(20, .31);
      expect(first, greaterThan(0));
      expect(await sway(60, .37), lessThanOrEqualTo(first + 2));
    },
  );

  // On the web an engine layer keeps the pictures in it until it is freed. Flutter's layers free theirs as they begin the next one.
  testWidgets(
    'the layers that glass begins in the scene of one frame are freed after the next',
    (t) async {
      await ready(t);
      final shown = ValueNotifier(true), begun = <ui.EngineLayer>[];
      addTearDown(shown.dispose);
      await t.pumpWidget(
        GlassApp(
          home: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(
                width: double.infinity,
                height: 80,
                child: MediaQuery(
                  data: MediaQueryData(padding: EdgeInsets.only(left: 60)),
                  child: GlassBackgroundExtension(
                    child: ColoredBox(color: Color(0xFF2E7D32)),
                  ),
                ),
              ),
              // Glass that comes and goes, alone and with other glass, and words that take their tone from it.
              ValueListenableBuilder(
                valueListenable: shown,
                builder: (context, shown, _) => Column(
                  children: [
                    Glass(shown: shown, child: const Text('Alone')),
                    Transform.rotate(
                      angle: .1,
                      child: GlassGroup(
                        spacing: 12,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Glass(child: Text('Beside')),
                            Glass(shown: shown, child: const Text('Together')),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              GlassButton(onPressed: () {}, child: const Text('Held')),
              GlassMenu(
                semanticLabel: 'Sort by',
                items: [
                  for (final name in ['Name', 'Date'])
                    GlassMenuItem(label: name, onPressed: () {}),
                ],
                child: const Text('Sort by'),
              ),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
      SceneBinding.instance.begun = begun;
      addTearDown(() => SceneBinding.instance.begun = null);
      final finger = await t.startGesture(t.getCenter(find.text('Held')));
      for (final on in [false, true]) {
        shown.value = on;
        await t.pumpAndSettle(const Duration(milliseconds: 16));
      }
      await finger.up();
      for (final menu in [true, false]) {
        menu
            ? await t.tap(find.text('Sort by'))
            : await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle(const Duration(milliseconds: 16));
      }
      // All but those of the last frame, which is on the screen.
      final before = [...begun];
      await pass(t);
      final view = t.binding.renderViews.single.debugLayer!;
      final still = {
        for (final layer in [view, ...t.layers])
          // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
          layer.engineLayer,
      };
      bool freed(ui.EngineLayer layer) {
        try {
          layer.dispose();
          return false;
        } on AssertionError {
          return true; // nobody frees one twice
        }
      }

      final left = <Type, int>{};
      for (final layer in before) {
        if (still.contains(layer) || freed(layer)) continue;
        left.update(layer.runtimeType, (n) => n + 1, ifAbsent: () => 1);
      }
      expect(before.length, greaterThan(100));
      expect(left, isEmpty, reason: 'of ${before.length}');
    },
  );

  // An app that shares pictures of its page draws no frame for them.
  testWidgets(
    'captures while nothing moves keep the layers of the last alone',
    (t) async {
      await ready(t);
      const page = Key('page');
      await t.pumpWidget(
        GlassApp(
          home: RepaintBoundary(
            key: page,
            child: GlassScope(
              child: Column(
                children: [
                  const SizedBox(
                    width: double.infinity,
                    height: 80,
                    child: MediaQuery(
                      data: MediaQueryData(padding: EdgeInsets.only(left: 60)),
                      child: GlassBackgroundExtension(
                        child: ColoredBox(color: Color(0xFF2E7D32)),
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: .1,
                    child: const GlassGroup(
                      child: Row(
                        children: [
                          Glass(child: Text('One')),
                          Glass(child: Text('Two')),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.binding.hasScheduledFrame, isFalse);
      // ignore: invalid_use_of_protected_member
      final layer = t.renderObject(find.byKey(page)).layer!;
      // Each capture's layers that Flutter's own don't keep.
      Future<List<ui.EngineLayer>> capture() async {
        final begun = <ui.EngineLayer>[];
        layer.buildScene(noting(begun)).dispose();
        await null;
        final kept = {
          for (final layer in t.layers)
            // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
            layer.engineLayer,
        };
        return [
          for (final layer in begun)
            if (!kept.contains(layer)) layer,
        ];
      }

      bool freed(ui.EngineLayer layer) {
        try {
          layer.dispose();
          return false;
        } on AssertionError {
          return true;
        }
      }

      final all = [for (var i = 0; i < 5; i++) await capture()];
      expect(t.binding.hasScheduledFrame, isFalse);
      // The last may still be read, however late.
      expect(all.last, isNotEmpty);
      for (final (i, layers) in all.indexed) {
        expect(layers.map(freed), everyElement(i < 4), reason: 'capture $i');
      }
    },
  );
}
