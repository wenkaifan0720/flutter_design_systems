import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// An item that is put in order near an end of its list: the list scrolls before the pointer is under a bar, and the item goes along.
void main() {
  const high = 40.0;
  late ScrollController scroll;
  late List<int> items;
  late List<(int, int)> moves;
  late StateSetter change;

  setUp(() {
    scroll = ScrollController();
    items = List.generate(60, (i) => i);
    moves = [];
  });
  tearDown(() => scroll.dispose());

  // A screen of 400 by 800 with a bar 100 high over the list and one of 60 at its foot.
  Future<void> list(
    WidgetTester t, {
    bool bars = true,
    bool inPage = false,
    double height = 800,
  }) async {
    t.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 40, bottom: 20);
    addTearDown(t.view.reset);
    Widget rows() => RawReorderableList<int>(
      items: items,
      labelOf: (item) => 'Item $item',
      controller: inPage ? null : scroll,
      shrinkWrap: inPage,
      onReorder: (from, to) => change(() {
        moves.add((from, to));
        items.insert(to, items.removeAt(from));
      }),
      itemBuilder: (context, item, reorder) => SizedBox(
        height: high,
        child: Row(
          children: [
            Expanded(child: Text('Item $item')),
            reorder.handle(SizedBox(width: 40, child: Text('=$item'))),
          ],
        ),
      ),
    );
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: height,
            child: StatefulBuilder(
              builder: (context, set) {
                change = set;
                final page = inPage
                    ? SingleChildScrollView(controller: scroll, child: rows())
                    : rows();
                return bars
                    ? RawScrollPadding(
                        padding: const EdgeInsets.only(top: 100, bottom: 60),
                        child: page,
                      )
                    : page;
              },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Takes [item] by its handle and goes with it to [y].
  Future<TestGesture> carry(WidgetTester t, int item, double y) async {
    final finger = await t.startGesture(t.getCenter(find.text('=$item')));
    await t.pump();
    await finger.moveBy(const Offset(0, 20));
    await t.pump(const Duration(milliseconds: 16));
    await finger.moveTo(Offset(380, y));
    await t.pump();
    return finger;
  }

  // How far the list goes in a second.
  Future<double> pace(WidgetTester t) async {
    final from = scroll.offset;
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 20));
    }
    return (scroll.offset - from) / .6;
  }

  for (final inPage in [false, true]) {
    final kind = inPage ? 'in a page' : 'of its own';
    // Before the bar at the foot, which begins at 740.
    for (final (y, speed) in [
      (685, 0),
      (700, 180),
      (730, 758),
      (760, 1200),
      (799, 1200),
    ]) {
      testWidgets('a list $kind goes on by $speed a second at $y', (t) async {
        await list(t, inPage: inPage);
        final finger = await carry(t, 5, y.toDouble());
        expect(await pace(t), closeTo(speed, 30));
        await finger.up();
        await t.pumpAndSettle();
        final rest = scroll.offset;
        await t.pump(const Duration(seconds: 1));
        expect(scroll.offset, rest);
      });
    }
  }

  // SwiftUI's on a Mac (macOS 26), over its foot at 740: 30 above it nothing, 18
  // above by about 75 a second, 8 above from 240 to 440 within 1.7 seconds.
  for (final (y, first, then) in [
    (710, 0, 0),
    (722, 75, 75),
    (732, 270, 440),
  ]) {
    testWidgets(
      'a list on a Mac goes on by $first a second at $y, then by $then',
      (t) async {
        await list(t);
        final mouse = await carry(t, 5, y.toDouble());
        expect(await pace(t), closeTo(first, 30));
        await t.pump(const Duration(milliseconds: 600));
        await t.pump(const Duration(milliseconds: 600));
        expect(await pace(t), closeTo(then, 30));
        await mouse.up();
        await t.pumpAndSettle();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets('it goes back before the item is under the bar at the top', (
    t,
  ) async {
    await list(t);
    scroll.jumpTo(1000);
    await t.pump();
    final finger = await carry(t, 35, 140);
    expect(await pace(t), closeTo(-180, 30));
    await finger.moveTo(const Offset(380, 160));
    await t.pump();
    expect(await pace(t), 0);
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('without a bar the safe area counts', (t) async {
    await list(t, bars: false);
    final finger = await carry(t, 5, 725);
    expect(await pace(t), 0);
    await finger.moveTo(const Offset(380, 740));
    await t.pump();
    expect(await pace(t), closeTo(180, 30));
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('the item comes to where the list has gone', (t) async {
    await list(t);
    final finger = await carry(t, 5, 730);
    await pace(t);
    await finger.moveTo(const Offset(380, 400));
    await t.pumpAndSettle();
    final place = ((scroll.offset + 400) / high).floor();
    expect(place, greaterThan(15));
    await finger.up();
    await t.pumpAndSettle();
    expect(moves.single.$1, 5);
    expect(moves.single.$2, closeTo(place, 1));
    // Flutter's list may leave it one place off the finger.
    expect(t.getCenter(find.text('Item 5')).dy, closeTo(400, 1.5 * high));
  });

  testWidgets('at the end it stops, and the item goes after the finger '
      'without a jump', (t) async {
    await list(t);
    final finger = await carry(t, 5, 799);
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(milliseconds: 20));
    }
    expect(scroll.offset, scroll.position.maxScrollExtent);
    double item() => t.getCenter(find.text('Item 5')).dy;
    expect(item(), 780);
    for (var y = 798.0; y > 700; y -= 4) {
      final was = item();
      await finger.moveTo(Offset(380, y));
      await t.pump();
      expect((item() - was).abs(), lessThan(13));
    }
    expect(item(), closeTo(700, 8));
    await finger.up();
    await t.pumpAndSettle();
    expect(moves.single.$1, 5);
  });

  testWidgets('Escape and new items end it', (t) async {
    await list(t);
    var finger = await carry(t, 5, 730);
    expect(await pace(t), greaterThan(700));
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    expect(await pace(t), 0);
    await finger.up();
    await t.pumpAndSettle();
    scroll.jumpTo(0);
    await t.pump();
    finger = await carry(t, 5, 730);
    expect(await pace(t), greaterThan(700));
    change(() => items.removeLast());
    await t.pump(const Duration(milliseconds: 20));
    await t.pump(const Duration(milliseconds: 20));
    expect(await pace(t), 0);
    await finger.up();
    await t.pumpAndSettle();
    expect(moves, isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'a list that ends before the screen does scrolls at its own end',
    (t) async {
      await list(t, bars: false, height: 400);
      final finger = await carry(t, 5, 340);
      expect(await pace(t), 0);
      await finger.moveTo(const Offset(380, 360));
      await t.pump();
      expect(await pace(t), closeTo((360 - 400 + 49.3) * 19.3, 30));
      await finger.up();
      await t.pumpAndSettle();
    },
  );
}
