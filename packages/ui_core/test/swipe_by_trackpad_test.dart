import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Two fingers on a trackpad, as a browser tells of them: as scrolling, which
// on a Mac runs on after they have lifted.
void main() {
  late List<String> told;
  late ScrollController list;
  setUp(() {
    told = [];
    list = ScrollController();
  });
  tearDown(() => list.dispose());

  Future<void> show(
    WidgetTester t, {
    TextDirection way = TextDirection.ltr,
    bool start = false,
  }) => t.pumpWidget(
    Directionality(
      textDirection: way,
      child: ListView(
        controller: list,
        children: [
          for (var i = 0; i < 30; i++)
            RawSwipeActions(
              startActions: [
                if (start) RawSwipeAction(label: 'Pin', onPressed: () {}),
              ],
              endActions: [
                RawSwipeAction(
                  label: 'Delete',
                  isDestructiveAction: true,
                  onPressed: () => told.add('deleted $i'),
                ),
              ],
              onOpenChanged: (open) => told.add('${open ? 'open' : 'shut'} $i'),
              onSwipingChanged: i == 2
                  ? (on) => told.add(on ? 'held' : 'let go')
                  : null,
              actionBuilder: (context, action, details) => Text(action.label),
              child: SizedBox(height: 60, child: Text('Row $i')),
            ),
        ],
      ),
    ),
  );

  // Turns of a wheel, 16 ms apart, over the row called [on].
  Future<void> turn(
    WidgetTester t,
    Iterable<Offset> by, {
    String on = 'Row 2',
  }) async {
    final fingers = TestPointer(7, PointerDeviceKind.trackpad);
    final at = Offset(400, t.getCenter(find.text(on)).dy);
    await t.sendEventToBinding(fingers.hover(at, timeStamp: clock));
    for (final way in by) {
      clock += const Duration(milliseconds: 16);
      await t.sendEventToBinding(fingers.scroll(way, timeStamp: clock));
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  double off(WidgetTester t, [int row = 2]) =>
      t.getTopLeft(find.text('Row $row')).dx;

  testWidgets('open and close a row, which goes along', (t) async {
    await show(t);
    await turn(t, [for (var i = 0; i < 5; i++) const Offset(11, 1)]);
    expect(off(t), -55);
    expect(told, ['held']);
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(told, unorderedEquals(['held', 'open 2', 'let go']));
    expect(off(t), -80);
    expect(list.offset, 0, reason: 'the list keeps still');
    told.clear();
    await turn(t, [for (var i = 0; i < 6; i++) const Offset(-10, 0)]);
    expect(off(t), -20);
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(told, containsAll(['held', 'let go', 'shut 2']));
    expect(off(t), 0);
  });

  testWidgets('what runs on after them moves nothing and runs no action', (
    t,
  ) async {
    await show(t);
    await turn(t, const [Offset(14, 0), Offset(30, 0), Offset(42, 0)]);
    // It gets slower for a second, 700 pixels in all.
    var fast = 40.0;
    await turn(t, [for (var i = 0; i < 60; i++) Offset(fast *= .945, 0)]);
    await t.pumpAndSettle();
    expect(told, containsAll(['held', 'let go', 'open 2']));
    expect(told, isNot(contains('deleted 2')));
    expect(off(t), -80);
  });

  testWidgets('pushed again while it runs on, it goes on', (t) async {
    await show(t);
    var fast = 30.0;
    await turn(t, [for (var i = 0; i < 20; i++) Offset(fast *= .93, 0)]);
    expect(told, contains('let go'));
    told.clear();
    await turn(t, [for (var i = 0; i < 4; i++) const Offset(-24, 0)]);
    expect(told, contains('held'));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(off(t), 0);
  });

  testWidgets(
    'aslant they open a row up to half a right angle, as on an iPad',
    (t) async {
      await show(t);
      await turn(t, [for (var i = 0; i < 6; i++) const Offset(10, 10)]);
      await t.pump(const Duration(milliseconds: 100));
      await t.pumpAndSettle();
      expect(told, contains('open 2'));
      expect(list.offset, 0, reason: 'the list keeps still');
      told.clear();
      await turn(t, [
        for (var i = 0; i < 6; i++) const Offset(10, 11),
      ], on: 'Row 4');
      await t.pumpAndSettle();
      expect(told, isNot(contains('open 4')));
      expect(list.offset, greaterThan(40));
    },
  );

  testWidgets('scroll the list as long as they went down first', (t) async {
    await show(t);
    await turn(t, [
      for (var i = 0; i < 6; i++) const Offset(1, 12),
      const Offset(9, 8),
      const Offset(3, 2),
    ]);
    await t.pumpAndSettle();
    expect(told, isEmpty);
    expect(list.offset, greaterThan(70));
  });

  testWidgets('all the way across run the action at the edge', (t) async {
    await show(t);
    await turn(t, [for (var i = 0; i < 40; i++) Offset(14 + i % 2, 0)]);
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(told, contains('deleted 2'));
  });

  testWidgets('to a side without actions do nothing', (t) async {
    await show(t);
    await turn(t, [for (var i = 0; i < 6; i++) const Offset(-12, 0)]);
    await t.pumpAndSettle();
    expect(told, isEmpty);
    expect(off(t), 0);
    await show(t, start: true);
    await turn(t, [for (var i = 0; i < 6; i++) const Offset(-12, 0)]);
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(told, contains('open 2'));
    expect(off(t), 80);
  });

  testWidgets('go with the fingers from right to left too', (t) async {
    await show(t, way: TextDirection.rtl);
    final rest = t.getTopRight(find.text('Row 2')).dx;
    await turn(t, [for (var i = 0; i < 5; i++) const Offset(-12, 0)]);
    expect(t.getTopRight(find.text('Row 2')).dx, rest + 60);
  });
}

Duration clock = Duration.zero;
