import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// From which pull on letting go runs the action at a row's edge. Apple's, with a finger that rests before it lifts: 430 points of a row of 794 on an
// iPad leave it open and 440 run it; 200 and 220 of a row of 370 on an iPhone.
void main() {
  final ran = <String>[];

  Future<void> pull(
    WidgetTester t,
    double width,
    double way, {
    int actions = 2,
    GlassDevice device = GlassDevice.mobile,
  }) async {
    ran.clear();
    t.view
      ..physicalSize = Size(width + 40, 1000)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            height: 70,
            child: GlassSwipeRow(
              endActions: [
                for (final name in ['Bin', 'Flag', 'More', 'Pin'].take(actions))
                  GlassSwipeAction(
                    label: name,
                    icon: const SizedBox.square(dimension: 20),
                    onPressed: () => ran.add(name),
                  ),
              ],
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    final row = t.getRect(find.byType(GlassSwipeRow));
    final finger = await t.startGesture(Offset(row.right - 30, row.center.dy));
    for (var i = 0; i < 40; i++) {
      await finger.moveBy(Offset(-way / 40, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 400));
    await finger.up();
    await t.pumpAndSettle();
  }

  for (final (what, width, open, runs) in [
    ("an iPad's", 794.0, 430.0, 440.0),
    ("an iPhone's", 370.0, 200.0, 220.0),
  ]) {
    testWidgets('$what row runs its action from the same pull on', (t) async {
      await pull(t, width, open);
      expect(ran, isEmpty, reason: '$open of $width');
      await pull(t, width, runs);
      expect(ran, ['Bin'], reason: '$runs of $width');
    });
  }

  testWidgets(
    'where more actions stand side by side it takes more than to show them',
    (t) async {
      await pull(t, 370, 235, actions: 3);
      expect(ran, isEmpty);
      await pull(t, 370, 280, actions: 3);
      expect(ran, ['Bin']);
    },
  );

  testWidgets("with a Mac's sizes it takes three quarters of the row", (
    t,
  ) async {
    await pull(t, 370, 260, device: GlassDevice.desktop);
    expect(ran, isEmpty);
    await pull(t, 370, 300, device: GlassDevice.desktop);
    expect(ran, ['Bin']);
  });
}
