import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// People make a table's columns wider by their edge and move them by their title: at once with a Mac's sizes, by a grip and after a hold with
// a finger's.
void main() {
  const ids = ['name', 'date', 'size', 'kind'];
  late GlassTableLayout layout;
  late List<GlassTableLayout> told;
  late List<int> sorted;
  late int builds;

  setUp(() {
    layout = const GlassTableLayout();
    told = [];
    sorted = [];
    builds = 0;
  });

  Future<void> show(
    WidgetTester t, {
    required bool mac,
    double width = 834,
    int rows = 4,
    bool opens = false,
    bool sorts = true,
    bool inPage = false,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..physicalSize = Size(width, 600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget table = StatefulBuilder(
      builder: (context, set) => GlassTable(
        columns: [
          for (final id in ids)
            GlassTableColumn(
              id: id,
              label: Text(id),
              onSort: sorts ? (i, _) => sorted.add(i) : null,
            ),
        ],
        rows: [
          for (var i = 0; i < rows; i++)
            GlassTableRow(
              key: ValueKey(i),
              cells: [
                for (final id in ids)
                  Builder(
                    builder: (context) {
                      builds++;
                      return Text('$id $i');
                    },
                  ),
              ],
              onExpansionChanged: opens ? (_) {} : null,
            ),
        ],
        layout: layout,
        onLayoutChanged: (now) {
          told.add(now);
          set(() => layout = now);
        },
      ),
    );
    if (inPage) {
      table = ListView(children: [table, const SizedBox(height: 2000)]);
    }
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: mac
              ? GlassSizes.desktop(child: table)
              : GlassSizes.touch(child: table),
        ),
      ),
    );
    await t.pump();
  }

  // Where the words of a column begin, in its title and in the first row.
  double start(WidgetTester t, String id) => t.getTopLeft(find.text(id)).dx;
  double cell(WidgetTester t, String id) => t.getTopLeft(find.text('$id 0')).dx;

  Future<TestGesture> press(
    WidgetTester t,
    Offset at,
    PointerDeviceKind kind,
  ) async {
    final hand = await t.createGesture(kind: kind);
    await hand.down(at);
    await t.pump();
    return hand;
  }

  testWidgets("a Mac's line after a title makes its column wider", (t) async {
    await show(t, mac: true);
    final line = Offset(start(t, 'date') - 11, 14),
        before = [for (final id in ids) start(t, id)];
    final hand = await press(t, line, PointerDeviceKind.mouse);
    await hand.moveBy(const Offset(40, 0));
    await t.pump();
    expect(
      [for (final id in ids) start(t, id)],
      [before[0], for (final x in before.skip(1)) x + 40],
    );
    for (final id in ids) {
      expect(cell(t, id), start(t, id));
    }
    expect(told, isEmpty);
    await hand.up();
    await t.pump();
    expect(told, hasLength(1));
    expect(sorted, isEmpty);
    await t.tap(find.text('size'), kind: PointerDeviceKind.mouse);
    expect(sorted, [2]);
    // Twice on the line: as wide as its words.
    for (var i = 0; i < 2; i++) {
      await t.tapAt(line + const Offset(40, 0), kind: PointerDeviceKind.mouse);
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(told, hasLength(2));
    expect(
      start(t, 'date') - 11 - t.getTopRight(find.text('name 0')).dx,
      moreOrLessEquals(5, epsilon: .5),
    );
    expect(sorted, [2]);
  });

  testWidgets("a Mac's title takes its column along at once", (t) async {
    await show(t, mac: true);
    final before = [for (final id in ids) start(t, id)];
    final hand = await press(
      t,
      t.getCenter(find.text('name')),
      PointerDeviceKind.mouse,
    );
    await hand.moveBy(const Offset(150, 0));
    await t.pumpAndSettle();
    expect(start(t, 'date'), before[0]);
    expect(cell(t, 'name'), before[0] + 150);
    await hand.up();
    await t.pumpAndSettle();
    expect(told.single.order, ['date', 'name', 'size', 'kind']);
    expect(start(t, 'name'), before[1]);
    expect(sorted, isEmpty);
  });

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets(
      'a grip on an iPad, and a title that is held, by ${kind.name}',
      (t) async {
        await show(t, mac: false);
        final before = [for (final id in ids) start(t, id)];
        expect(cell(t, 'date'), before[1]);
        final y = t.getCenter(find.text('name')).dy,
            grip = Offset(before[1] - 14, y);
        expect(
          [
            for (final box in t.widgetList<SizedBox>(find.byType(SizedBox)))
              if (box.width == 4) t.getCenter(find.byWidget(box)),
          ],
          [for (final x in before.skip(1)) Offset(x - 14, y), anything],
        );
        final hand = await press(t, grip, kind);
        await hand.moveBy(const Offset(30, 0));
        await t.pump();
        expect(start(t, 'date'), before[1] + 30);
        await hand.up();
        await t.pump();
        expect(told, hasLength(1));
        await t.tap(find.text('name'), kind: kind);
        expect(sorted, [0]);
        await t.pump(const Duration(milliseconds: 300));
        // A title that isn't held first stays.
        await t.drag(find.text('name'), const Offset(260, 0), kind: kind);
        await t.pumpAndSettle();
        expect(told, hasLength(1));
        final held = await press(t, t.getCenter(find.text('name')), kind);
        await t.pump(const Duration(milliseconds: 600));
        await held.moveBy(const Offset(180, 0));
        await t.pump();
        await held.up();
        await t.pumpAndSettle();
        expect(told.last.order, ['date', 'name', 'size', 'kind']);
        expect(sorted, [0]);
      },
    );
  }

  testWidgets('narrow, on a phone, there are no columns to change', (t) async {
    layout = const GlassTableLayout(order: ['size', 'name', 'date', 'kind']);
    await show(t, mac: false, width: 402);
    expect(find.text('name 0'), findsOneWidget);
    expect(find.text('size 0'), findsNothing);
    expect(find.text('name'), findsNothing);
  });

  testWidgets('where rows open, the first column stays first', (t) async {
    layout = const GlassTableLayout(order: ['size', 'name', 'date', 'kind']);
    await show(t, mac: true, opens: true);
    expect(start(t, 'name'), lessThan(start(t, 'size')));
    expect(start(t, 'size'), lessThan(start(t, 'date')));
    await t.drag(
      find.text('name'),
      const Offset(300, 0),
      kind: PointerDeviceKind.mouse,
    );
    await t.drag(
      find.text('size'),
      const Offset(-300, 0),
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    expect(told, isEmpty);
  });

  testWidgets('of 1,000 rows none is built again while a hand drags', (
    t,
  ) async {
    await show(t, mac: true, rows: 1000);
    for (final at in [
      Offset(start(t, 'date') - 11, 14),
      t.getCenter(find.text('size')),
    ]) {
      final hand = await press(t, at, PointerDeviceKind.mouse);
      builds = 0;
      for (var i = 0; i < 60; i++) {
        await hand.moveBy(const Offset(3, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(builds, 0);
      await hand.up();
      await t.pumpAndSettle();
    }
    expect(told, hasLength(2));
  });

  testWidgets('wider than the page it scrolls sideways, and the page down', (
    t,
  ) async {
    layout = const GlassTableLayout(
      widths: {'name': 500, 'date': 400, 'size': 200, 'kind': 200},
    );
    await show(t, mac: false, rows: 20, inPage: true);
    final x = cell(t, 'name'), y = t.getTopLeft(find.text('name 0')).dy;
    await t.drag(find.text('name 2'), const Offset(-200, 0));
    await t.pumpAndSettle();
    expect(cell(t, 'name'), lessThan(x - 150));
    expect(cell(t, 'date'), start(t, 'date'));
    expect(t.getTopLeft(find.text('name 0')).dy, y);
    final along = cell(t, 'date');
    await t.drag(find.text('date 5'), const Offset(0, -30));
    await t.pump();
    expect(t.getTopLeft(find.text('date 0')).dy, lessThan(y));
    expect(cell(t, 'date'), along);
  });

  testWidgets('on a Mac a bar shows how far it is scrolled sideways', (
    t,
  ) async {
    const bar = Color(0x59000000);
    final table = find.byType(GlassTable);
    await show(t, mac: true);
    await t.sendEventToBinding(
      PointerScrollEvent(
        position: t.getCenter(table),
        scrollDelta: const Offset(50, 0),
      ),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(t.renderObject(table), isNot(paints..rrect(color: bar)));
    layout = const GlassTableLayout(
      widths: {'name': 500, 'date': 400, 'size': 200, 'kind': 200},
    );
    await t.pumpWidget(const SizedBox());
    await show(t, mac: true);
    await t.sendEventToBinding(
      PointerScrollEvent(
        position: t.getCenter(table),
        scrollDelta: const Offset(50, 0),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(t.renderObject(table), paints..rrect(color: bar));
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(t.renderObject(table), isNot(paints..rrect(color: bar)));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('two fingers on a trackpad scroll it, over a grip too', (
    t,
  ) async {
    layout = const GlassTableLayout(
      widths: {'name': 500, 'date': 400, 'size': 200, 'kind': 200},
    );
    await show(t, mac: false);
    final x = start(t, 'date');
    final fingers = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await fingers.panZoomStart(
      Offset(x - 14, t.getCenter(find.text('date')).dy),
    );
    for (var i = 1; i <= 6; i++) {
      await fingers.panZoomUpdate(
        Offset(x - 14, t.getCenter(find.text('date')).dy),
        pan: Offset(-20.0 * i, 0),
      );
      await t.pump(const Duration(milliseconds: 16));
    }
    await fingers.panZoomEnd();
    await t.pumpAndSettle();
    expect(told, isEmpty);
    expect(start(t, 'date'), lessThan(x - 60));
  });

  testWidgets('one that fits is not pulled sideways', (t) async {
    await show(t, mac: false);
    final x = start(t, 'name');
    final hand = await press(
      t,
      t.getCenter(find.text('name 2')),
      PointerDeviceKind.touch,
    );
    for (var i = 0; i < 6; i++) {
      await hand.moveBy(const Offset(20, 0));
      await t.pump(const Duration(milliseconds: 16));
      expect(start(t, 'name'), x);
    }
    await hand.up();
    await t.pumpAndSettle();
  });

  testWidgets('keys on a title, one that does not sort too', (t) async {
    for (final sorts in [true, false]) {
      layout = const GlassTableLayout();
      told.clear();
      await show(t, mac: true, sorts: sorts);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await t.pumpAndSettle();
      expect(told.single.order, ['date', 'name', 'size', 'kind']);
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pumpAndSettle();
      expect(
        told.last.widths['name'],
        moreOrLessEquals(told.first.widths['name']! - 10, epsilon: .01),
      );
      await t.pumpWidget(const SizedBox());
    }
  });
}
