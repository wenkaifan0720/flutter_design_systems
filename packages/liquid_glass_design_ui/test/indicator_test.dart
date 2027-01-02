import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// An iPhone's scroll indicator, taken by a finger that rests on it (iOS 27.2).
void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  late ScrollController list;
  late List<int> pressed;
  setUp(() {
    list = ScrollController();
    pressed = [];
  });
  tearDown(() => list.dispose());

  Future<void> show(
    WidgetTester t, {
    bool reverse = false,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 800);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: ListView.builder(
            controller: list,
            reverse: reverse,
            itemExtent: 50,
            itemCount: 300,
            itemBuilder: (context, i) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => pressed.add(i),
              child: Text('Row $i'),
            ),
          ),
        ),
      ),
    );
    // It comes as the list moves.
    await t.drag(find.byType(ListView), Offset(0, reverse ? 60 : -60));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
  }

  CustomPaint bar(WidgetTester t) => t.widget(
    find.byWidgetPredicate(
      (w) => w is CustomPaint && w.foregroundPainter is ScrollbarPainter,
    ),
  );
  double wide(WidgetTester t) =>
      (bar(t).foregroundPainter! as ScrollbarPainter).thickness;

  Future<TestGesture> rest(
    WidgetTester t,
    Offset at, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
  }) async {
    final finger = await t.startGesture(at, kind: kind);
    await t.pump(const Duration(milliseconds: 260));
    await t.pump(const Duration(milliseconds: 110));
    return finger;
  }

  for (final way in TextDirection.values) {
    testWidgets('a finger that rests on it takes the list along, ${way.name}', (
      t,
    ) async {
      await show(t, way: way);
      expect(wide(t), 3);
      final from = list.offset, x = way == TextDirection.ltr ? 386.0 : 4.0;
      final finger = await rest(t, Offset(x, 12));
      expect(wide(t), 8);
      await finger.moveBy(const Offset(0, 100));
      await t.pump();
      // 300 rows of 50 on a screen of 800: the indicator is 42 high and has 752 points to go.
      final there = list.offset - from;
      expect(there, closeTo(100 * 14200 / 752, 20));
      await finger.moveBy(const Offset(0, 100));
      await t.pump();
      expect(list.offset - from, closeTo(2 * there, 20));
      await finger.up();
      await t.pumpAndSettle();
      expect(
        list.offset - from,
        closeTo(2 * there, 20),
        reason: 'it stays where it was let go',
      );
      expect(wide(t), 3);
      expect(pressed, isEmpty);
    }, variant: ios);
  }

  testWidgets(
    'it stops at both ends of the list, and there waits for the finger',
    (t) async {
      await show(t);
      final from = list.offset;
      final finger = await rest(t, const Offset(386, 12));
      for (final (by, at) in [
        (-200.0, 0.0),
        (1400.0, 14200.0),
        (-300.0, 14200.0),
      ]) {
        await finger.moveBy(Offset(0, by));
        await t.pump();
        expect(list.offset, inInclusiveRange(-.5, 14200.5));
        expect(list.offset, closeTo(at, .5));
      }
      await finger.moveTo(const Offset(386, 412));
      await t.pump();
      expect(list.offset - from, closeTo(400 * 14200 / 752, 60));
      await finger.up();
      await t.pumpAndSettle();
    },
    variant: ios,
  );

  testWidgets('in a list that grows upwards too', (t) async {
    await show(t, reverse: true);
    final from = list.offset;
    final finger = await rest(t, const Offset(386, 788));
    await finger.moveBy(const Offset(0, -100));
    await t.pump();
    expect(list.offset - from, closeTo(100 * 14200 / 752, 20));
    await finger.up();
    await t.pumpAndSettle();
  }, variant: ios);

  testWidgets(
    'a finger that moves at once scrolls the page there, and a tap is the row’s',
    (t) async {
      await show(t);
      final from = list.offset;
      await t.timedDragFrom(
        const Offset(386, 40),
        const Offset(0, 100),
        const Duration(milliseconds: 120),
      );
      await t.pump();
      expect(list.offset, lessThanOrEqualTo(from));
      await t.pumpAndSettle();
      await show(t);
      await t.tapAt(const Offset(386, 12));
      expect(pressed, hasLength(1));
      await t.pumpAndSettle();
    },
    variant: ios,
  );

  testWidgets('gone, it can’t be taken', (t) async {
    await show(t);
    await t.pumpAndSettle(const Duration(milliseconds: 100));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    final from = list.offset;
    final finger = await rest(t, const Offset(386, 12));
    await finger.moveBy(const Offset(0, 100));
    await t.pump();
    expect(list.offset, lessThanOrEqualTo(from));
    await finger.up();
    await t.pumpAndSettle();
  }, variant: ios);

  testWidgets('a finger that is lost lets it go', (t) async {
    await show(t);
    final finger = await rest(t, const Offset(386, 12));
    await finger.moveBy(const Offset(0, 50));
    await t.pump();
    final there = list.offset;
    await finger.cancel();
    await t.pumpAndSettle();
    expect(list.offset, closeTo(there, 1));
    expect(wide(t), 3);
  }, variant: ios);
}
