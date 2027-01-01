import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The rows of a menu move while it opens: in from its button, a little past their place and back.
void main() {
  late List<String> ran;
  setUp(() => ran = []);

  Finder row(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(GlassRow));

  // Opens it and stops as soon as a row can be pressed, well before it is at rest.
  Future<void> opening(WidgetTester t, {double text = 1}) async {
    await ready(t, size: const Size(420, 760));
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      GlassApp(
        device: GlassDevice.mobile,
        home: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: GlassButtonGroup(
              items: [
                GlassBarItem.menu(
                  icon: const Text('M'),
                  semanticLabel: 'More',
                  menu: [
                    for (final label in ['Open', 'Leave', 'Rename'])
                      GlassMenuItem(
                        label: label,
                        onPressed: () => ran.add(label),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('M'));
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (find.text('Open').hitTestable().evaluate().isNotEmpty) return;
    }
    fail('It did not open.');
  }

  Future<TestGesture> press(
    WidgetTester t,
    PointerDeviceKind kind,
    Offset at,
  ) async {
    final gesture = await t.createGesture(kind: kind);
    if (kind == PointerDeviceKind.mouse) {
      await gesture.addPointer(location: at);
    }
    await gesture.down(at);
    return gesture;
  }

  // Stops where the rows are furthest past their place.
  Future<void> past(WidgetTester t) async {
    await opening(t);
    for (var i = 0; i < 60; i++) {
      final was = t.getRect(row('Open')).top;
      await t.pump(const Duration(milliseconds: 16));
      if (t.getRect(row('Open')).top < was) return;
    }
    fail('It went past nothing.');
  }

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    for (final (label, early, then) in [
      ('Leave', true, 'Open'),
      ('Open', false, 'Leave'),
      ('Rename', false, null),
    ]) {
      testWidgets('a ${kind.name} that rests chooses $label, which it pressed, '
          'though ${then ?? 'nothing'} is there by then', (t) async {
        // By the time a row can be pressed, rows of the usual size have only to settle upwards. Very large ones still come down.
        await (early ? opening(t, text: 3.1) : past(t));
        final was = t.getRect(row(label)),
            at = Offset(was.center.dx, early ? was.top + 3 : was.bottom - 3),
            gesture = await press(t, kind, at);
        await t.pumpAndSettle();
        expect(
          [
            for (final other in ['Open', 'Leave', 'Rename'])
              if (t.getRect(row(other)).contains(at)) other,
          ],
          [?then],
        );
        await gesture.up();
        await t.pumpAndSettle();
        expect(ran, [label]);
      });
    }

    testWidgets('a ${kind.name} that goes on to another row chooses that one', (
      t,
    ) async {
      await opening(t);
      final gesture = await press(t, kind, t.getCenter(row('Open')));
      await t.pumpAndSettle();
      await gesture.moveTo(t.getCenter(row('Rename')));
      await t.pump();
      await gesture.up();
      await t.pumpAndSettle();
      expect(ran, ['Rename']);
    });
  }
}
