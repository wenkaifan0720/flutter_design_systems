import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The pickers' popovers on a phone held sideways and in a low window: all of them can be reached.
void main() {
  late Color colour;
  late DateTime day;

  Future<void> show(
    WidgetTester t,
    Size size,
    Widget Function(StateSetter set) part,
  ) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    colour = const Color(0xFF0088FF);
    day = DateTime(2026, 3, 9);
    await t.pumpWidget(
      GlassApp(
        home: GlassScope(
          child: Center(
            child: StatefulBuilder(builder: (context, set) => part(set)),
          ),
        ),
      ),
    );
  }

  Widget well(StateSetter set) => GlassColorWell(
    value: colour,
    semanticLabel: 'Colour',
    onChanged: (c) => set(() => colour = c),
  );

  Widget dates(StateSetter set) => GlassDatePicker(
    value: day,
    semanticLabel: 'Day',
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: (d) => set(() => day = d),
  );

  Finder scroller() => find
      .descendant(
        of: find.byType(Glass),
        matching: find.byType(SingleChildScrollView),
      )
      .first;

  for (final size in const [Size(874, 402), Size(1000, 320), Size(500, 400)]) {
    testWidgets('the colour picker at $size', (t) async {
      final heard = t.ensureSemantics();
      await show(t, size, well);
      await t.tap(find.byType(GlassColorWell));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final opacity = find.bySemanticsLabel(RegExp('Opacity'));
      await t.ensureVisible(opacity.first);
      await t.pumpAndSettle();
      expect(opacity.hitTestable(), findsWidgets);
      heard.dispose();
    });
  }

  for (final size in const [Size(874, 402), Size(600, 300)]) {
    testWidgets('the calendar at $size', (t) async {
      await show(t, size, dates);
      await t.tap(find.byType(GlassDatePicker));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.drag(scroller(), const Offset(0, -400), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(day, DateTime(2026, 3, 9));
      expect(find.text('31').hitTestable(), findsOneWidget);
      await t.tap(find.text('31'));
      await t.pumpAndSettle();
      expect(day.day, 31);
    });
  }

  testWidgets('with room for all of it, it stands still', (t) async {
    await show(t, const Size(874, 1210), dates);
    await t.tap(find.byType(GlassDatePicker));
    await t.pumpAndSettle();
    final at = t.getTopLeft(find.text('31'));
    final finger = await t.startGesture(t.getCenter(find.text('18')));
    await finger.moveBy(const Offset(0, -60));
    await t.pump();
    expect(t.getTopLeft(find.text('31')), at);
    await finger.up();
  });
}
