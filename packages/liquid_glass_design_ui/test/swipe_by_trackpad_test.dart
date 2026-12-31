import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Two fingers on a trackpad open a row's actions as one finger does: in an app they come as a pan, in a browser as scrolling.
void main() {
  SceneBinding.instance;
  const size = Size(390, 600);
  late List<String> told;
  setUp(() => told = []);

  Future<void> show(WidgetTester t) async {
    await ready(t, size: size);
    GlassSwipeAction action(String name, {bool goes = false}) =>
        GlassSwipeAction(
          label: name,
          icon: const SizedBox.square(dimension: 20),
          isDestructiveAction: goes,
          onPressed: () => told.add(name),
        );
    await t.pumpWidget(
      stage(
        size: size,
        ListView(
          children: [
            for (var i = 0; i < 6; i++)
              GlassSwipeRow(
                key: ValueKey(i),
                startActions: [action('Pin')],
                endActions: [
                  action('Delete', goes: true),
                  action('Mute'),
                  action('Share'),
                ],
                child: SizedBox(height: 60, child: Text('Row $i')),
              ),
          ],
        ),
      ),
    );
  }

  double off(WidgetTester t) => t.getTopLeft(find.text('Row 2')).dx;

  // The row pulled by [way] in twelve steps, by what a finger, an app and a browser each send.
  Future<void> pull(WidgetTester t, String by, double way) async {
    final at = t.getCenter(find.byKey(const ValueKey(2)));
    Future<void> steps(Future<void> Function(int i, Duration at) step) async {
      for (var i = 1; i <= 12; i++) {
        _clock += const Duration(milliseconds: 16);
        await step(i, _clock);
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    switch (by) {
      case 'a finger':
        final finger = await t.startGesture(at);
        await steps((i, now) => finger.moveBy(Offset(way / 12, 0)));
        await t.pump(const Duration(milliseconds: 200));
        await finger.up();
      case 'an app':
        final two = await t.createGesture(kind: PointerDeviceKind.trackpad);
        await two.panZoomStart(at);
        await steps(
          (i, now) => two.panZoomUpdate(at, pan: Offset(way * i / 12, 0)),
        );
        await t.pump(const Duration(milliseconds: 200));
        await two.panZoomEnd();
      default:
        final two = TestPointer(9, PointerDeviceKind.trackpad);
        await t.sendEventToBinding(two.hover(at));
        await steps(
          // A hand is never quite even.
          (i, now) => t.sendEventToBinding(
            two.scroll(
              Offset(-way / 12 + (i.isEven ? 1 : -1), 0),
              timeStamp: now,
            ),
          ),
        );
        await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpAndSettle();
  }

  for (final (side, way) in [('end', -90.0), ('start', 60.0)]) {
    testWidgets('the row opens at its $side as far as under a finger', (
      t,
    ) async {
      final open = <String, double>{};
      for (final by in ['a finger', 'an app', 'a browser']) {
        await t.pumpWidget(const SizedBox());
        await show(t);
        await pull(t, by, way);
        open[by] = off(t);
      }
      expect(open['a finger']!.abs(), greaterThan(40));
      expect(open['an app'], moreOrLessEquals(open['a finger']!, epsilon: .5));
      expect(
        open['a browser'],
        moreOrLessEquals(open['a finger']!, epsilon: .5),
      );
    });
  }

  for (final by in ['an app', 'a browser']) {
    testWidgets('pulled all the way in $by, Delete runs once', (t) async {
      await show(t);
      await pull(t, by, -360);
      expect(told, ['Delete']);
    });
  }
}

Duration _clock = Duration.zero;
