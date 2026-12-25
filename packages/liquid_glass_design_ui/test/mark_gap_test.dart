import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassLayer;
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;

import 'scene.dart';

// At rest the mark of the chosen tab or segment has the same room to what it lies in all the way round, in the ends too: 4 points on glass,
// 2 in a segmented control's trough. What a finger lifts is a lens, and may go past it.
void main() {
  SceneBinding.instance;
  const names = ['Today', 'Places', 'Glass', 'You', 'Mail', 'Files'];
  const texts = [.8, 1.0, 1.3, 2.0, 3.1], size = Size(700, 640);

  List<Offset> points(Path path, double step) => [
    for (final line in path.computeMetrics())
      for (var at = 0.0; at < line.length; at += step)
        line.getTangentForOffset(at)!.position,
  ];

  // The least room between the mark and the outline of what it lies in.
  double gap(WidgetTester t, Path pane) {
    final lens = t.widget<LensPane>(find.byType(LensPane)).motion,
        mark = lens.rect.shift(t.getTopLeft(find.byType(LensPane)));
    final edge = points(pane, 1);
    var least = double.infinity;
    for (final p in points(const GlassShape.capsule().path(mark), 1.5)) {
      if (!pane.contains(p)) return -1;
      for (final q in edge) {
        least = math.min(least, (p - q).distanceSquared);
      }
    }
    return math.sqrt(least);
  }

  Path glass(WidgetTester t, Type part) =>
      GlassShape.rounded(t.layers.whereType<GlassLayer>().single.laws.radius)
          .path(t.getRect(find.byType(part)));

  Future<void> show(WidgetTester t, Widget part, double text, bool desk) =>
      t.pumpWidget(
        stage(
          desk
              ? GlassSizes.desktop(child: part)
              : GlassSizes.touch(child: part),
          size: size,
          text: text,
        ),
      );

  Widget box(double side) => SizedBox.square(dimension: side);

  for (var count = 2; count <= 6; count++) {
    for (final (ends, leading, trailing) in [
      ('nothing at its ends', false, false),
      ('a mark above them', true, false),
      ('a picture at its foot', false, true),
      ('both', true, true),
    ]) {
      testWidgets('a rail of $count tabs, $ends', (t) async {
        await ready(t, size: size);
        for (final (height, desk) in [
          (null, false),
          (620.0, false),
          (null, true),
          (620.0, true),
        ]) {
          for (final text in texts) {
            for (final index in [0, count - 1]) {
              await show(
                t,
                SizedBox(
                  key: UniqueKey(),
                  height: height,
                  child: GlassTabBar.rail(
                    tabs: [
                      for (final name in names.take(count))
                        GlassTab(label: name, icon: box(20)),
                    ],
                    index: index,
                    onChanged: (_) {},
                    leading: leading ? box(32) : null,
                    trailing: trailing ? box(28) : null,
                  ),
                ),
                text,
                desk,
              );
              final radius = t.layers
                  .whereType<GlassLayer>()
                  .single
                  .laws
                  .radius;
              expect(
                gap(t, glass(t, GlassTabBar)),
                // The glass's corner eases into its sides over a longer way than the mark's round end: 1.8 % of its radius less at the
                // least, 3.37 at 36 and 3.28 at 41.
                inInclusiveRange(4 - .018 * radius - .02, 4.1),
                reason:
                    'tab $index, ${height ?? 'its own'} high, text $text, desktop $desk',
              );
            }
          }
        }
      });
    }
  }

  // With short names a rail is at its narrowest, and with large text its chosen mark is higher than it is wide: the glass is round about
  // the mark's own ends all the same.
  testWidgets('a rail of short names, its mark higher than it is wide', (
    t,
  ) async {
    await ready(t, size: size);
    for (final desk in [false, true]) {
      for (final text in [1.3, 2.0, 3.1]) {
        for (final index in [0, 2]) {
          await show(
            t,
            KeyedSubtree(
              key: UniqueKey(),
              child: GlassTabBar.rail(
                tabs: [
                  for (final name in ['A', 'B', 'C'])
                    GlassTab(label: name, icon: box(20)),
                ],
                index: index,
                onChanged: (_) {},
              ),
            ),
            text,
            desk,
          );
          final mark = t.widget<LensPane>(find.byType(LensPane)).motion.rect;
          expect(
            mark.height,
            greaterThan(mark.width),
            reason: 'text $text, desktop $desk',
          );
          final radius = t.layers.whereType<GlassLayer>().single.laws.radius;
          expect(
            gap(t, glass(t, GlassTabBar)),
            inInclusiveRange(4 - .018 * radius - .02, 4.1),
            reason: 'tab $index, text $text, desktop $desk',
          );
        }
      }
    }
  });

  for (var count = 2; count <= 5; count++) {
    testWidgets('a bar and a strip of $count tabs', (t) async {
      await ready(t, size: size);
      for (final (strip, desk) in [
        (false, false),
        (true, false),
        (false, true),
        (true, true),
      ]) {
        for (final text in texts) {
          for (final index in [0, count - 1]) {
            final tabs = [
              for (final name in names.take(count))
                GlassTab(label: name, icon: strip ? null : box(20)),
            ];
            await show(
              t,
              KeyedSubtree(
                key: UniqueKey(),
                child: strip
                    ? GlassTabBar.strip(
                        tabs: tabs,
                        index: index,
                        onChanged: (_) {},
                      )
                    : GlassTabBar(tabs: tabs, index: index, onChanged: (_) {}),
              ),
              text,
              desk,
            );
            expect(
              gap(t, glass(t, GlassTabBar)),
              inInclusiveRange(3.5, 4.1),
              reason:
                  'tab $index, ${strip ? 'strip' : 'bar'}, text $text, desktop $desk',
            );
          }
        }
      }
    });

    testWidgets('a segmented control of $count', (t) async {
      await ready(t, size: size);
      for (final (text, desk) in [
        for (final text in texts) ...[(text, false), (text, true)],
      ]) {
        for (final value in [0, count - 1]) {
          await show(
            t,
            SizedBox(
              key: UniqueKey(),
              width: 480,
              // With a Mac's sizes only tabs have their mark inside the trough.
              child: GlassSegmentedControl<int>(
                tabs: desk,
                children: {for (var i = 0; i < count; i++) i: Text(names[i])},
                value: value,
                onChanged: (_) {},
              ),
            ),
            text,
            desk,
          );
          expect(
            gap(
              t,
              const GlassShape.capsule().path(t.getRect(find.byType(LensPane))),
            ),
            inInclusiveRange(1.5, 2.1),
            reason: 'segment $value, text $text, desktop $desk',
          );
        }
      }
    });
  }
}
