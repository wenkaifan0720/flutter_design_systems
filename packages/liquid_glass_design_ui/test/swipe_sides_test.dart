import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// One action behind both sides of a row, as an app writes that makes it once: each side opens at its own end, as wide as its own actions need.
void main() {
  testWidgets('the same action may be on both sides', (t) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    GlassSwipeAction action(String name) => GlassSwipeAction(
      label: name,
      icon: SizedBox.square(key: ValueKey(name), dimension: 12),
      onPressed: () {},
    );
    final flag = action('Flag');
    await t.pumpWidget(
      GlassApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 370,
            height: 80,
            child: GlassSwipeRow(
              startActions: [flag],
              endActions: [action('Bin'), flag],
              child: const SizedBox.expand(key: Key('row')),
            ),
          ),
        ),
      ),
    );
    final row = find.byKey(const Key('row'));
    Future<void> swipe(double way) async {
      await t.timedDrag(row, Offset(way, 0), const Duration(milliseconds: 400));
      await t.pumpAndSettle();
    }

    await swipe(-150);
    expect(t.getRect(row).left, closeTo(16 - 134, 1));
    final bin = t.getRect(find.byKey(const ValueKey('Bin'))),
        end = t.getRect(find.byKey(const ValueKey('Flag')));
    // As wide as the longer name, 52, and 10 apart.
    expect(bin.left - end.left, closeTo(62, 1));
    await t.tap(find.byKey(const Key('row')), warnIfMissed: false);
    await t.pumpAndSettle();
    await swipe(150);
    expect(t.getRect(row).left, closeTo(16 + 72, 1));
    expect(t.getRect(find.byKey(const ValueKey('Flag'))).left, lessThan(80));
  });
}
