import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A stepper on a page that scrolls.
void main() {
  late double value;
  late ScrollController scroll;

  Future<Offset> show(WidgetTester t) async {
    value = 5;
    scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      GlassApp(
        home: GlassScope(
          child: ListView(
            controller: scroll,
            children: [
              const SizedBox(height: 300),
              Center(
                child: StatefulBuilder(
                  builder: (context, setState) => GlassStepper(
                    value: value,
                    onChanged: (v) => setState(() => value = v),
                  ),
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    return t.getCenter(find.byType(GlassStepper)) + const Offset(25, 0);
  }

  for (final by in [-200.0, 100.0]) {
    testWidgets(
      'a scroll that starts on it scrolls and leaves its value ($by)',
      (t) async {
        final plus = await show(t);
        scroll.jumpTo(150);
        await t.pump();
        await t.timedDragFrom(
          plus - const Offset(0, 150),
          Offset(0, by),
          const Duration(milliseconds: 120),
        );
        await t.pumpAndSettle();
        expect(value, 5);
        expect(scroll.offset, by < 0 ? greaterThan(200) : lessThan(120));
      },
    );
  }

  testWidgets('a tap steps once', (t) async {
    await t.tapAt(await show(t));
    await t.pump(const Duration(seconds: 2));
    expect(value, 6);
  });

  testWidgets(
    'held, it keeps the finger and steps every half second, then faster',
    (t) async {
      final finger = await t.startGesture(await show(t));
      await t.pump(const Duration(milliseconds: 160));
      await finger.moveBy(const Offset(4, 0));
      Future<void> after(int ms, double steps) async {
        await t.pump(Duration(milliseconds: ms));
        expect(value - 5, steps);
      }

      await after(480, 0);
      await after(20, 1);
      await after(2480, 5);
      await after(20, 6);
      await after(110, 7);
      await after(300, 10);
      await finger.up();
      await after(2000, 10);
      expect(scroll.offset, 0);
    },
  );

  testWidgets('let go before the first of these it steps once', (t) async {
    final finger = await t.startGesture(await show(t));
    await t.pump(const Duration(milliseconds: 400));
    expect(value, 5);
    await finger.up();
    expect(value, 6);
  });

  testWidgets('the half under the finger is held; off both, none', (t) async {
    final plus = await show(t), finger = await t.startGesture(plus);
    await t.pump(const Duration(milliseconds: 200));
    await finger.moveBy(const Offset(-50, 0));
    await t.pump(const Duration(milliseconds: 550));
    expect(value, 4);
    await finger.moveBy(const Offset(0, -80));
    await t.pump(const Duration(seconds: 2));
    expect(scroll.offset, 0);
    await finger.up();
    expect(value, 4);
  });

  testWidgets('a hold ends when the stepper goes', (t) async {
    final finger = await t.startGesture(await show(t));
    await t.pump(const Duration(milliseconds: 700));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
    await finger.up();
    expect(value, 6);
  });
}
