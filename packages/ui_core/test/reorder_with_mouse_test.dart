import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A mouse drags an item from anywhere on it, where the list says so.
void main() {
  late List<String> items, taps;
  setUp(() {
    items = ['a', 'b', 'c'];
    taps = [];
  });

  Future<void> pump(
    WidgetTester t, {
    bool mouse = true,
    bool longPress = true,
  }) => t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <R>(settings, builder) =>
          PageRouteBuilder<R>(pageBuilder: (context, _, _) => builder(context)),
      home: StatefulBuilder(
        builder: (context, setState) => RawReorderableList<String>(
          items: items,
          labelOf: (s) => s,
          dragWithMouse: mouse,
          longPressToDrag: longPress,
          onReorder: (from, to) =>
              setState(() => items.insert(to, items.removeAt(from))),
          itemBuilder: (context, item, reorder) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps.add(item),
            child: SizedBox(
              height: 50,
              child: Row(
                children: [
                  Expanded(child: Text('row $item')),
                  reorder.handle(
                    SizedBox(
                      key: ValueKey('grip $item'),
                      width: 40,
                      height: 50,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> drag(
    WidgetTester t,
    Finder from,
    double by, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
    Duration rest = Duration.zero,
  }) async {
    final g = await t.startGesture(t.getCenter(from), kind: kind);
    await t.pump(rest);
    for (var i = 0; i < 10; i++) {
      await g.moveBy(Offset(0, by / 10));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await t.pumpAndSettle();
  }

  for (final longPress in [true, false]) {
    testWidgets('at once, long press $longPress', (t) async {
      await pump(t, longPress: longPress);
      await drag(t, find.text('row a'), 105);
      expect(items, ['b', 'c', 'a']);
      expect(taps, isEmpty);
      // By the handle as well, and again.
      await drag(t, find.byKey(const ValueKey('grip a')), -105);
      expect(items, ['a', 'b', 'c']);
      await drag(t, find.text('row c'), -55);
      expect(items, ['a', 'c', 'b']);
    });
  }

  testWidgets('a click that slips by a few pixels is a click', (t) async {
    await pump(t);
    await drag(t, find.text('row b'), 4);
    expect(taps, ['b']);
    expect(items, ['a', 'b', 'c']);
  });

  testWidgets('a finger still scrolls, or holds first', (t) async {
    await pump(t);
    await drag(t, find.text('row a'), 105, kind: PointerDeviceKind.touch);
    expect(items, ['a', 'b', 'c']);
    await drag(
      t,
      find.text('row a'),
      105,
      kind: PointerDeviceKind.touch,
      rest: const Duration(milliseconds: 600),
    );
    expect(items, ['b', 'c', 'a']);
  });

  testWidgets('where the list does not say so, by the handle alone', (t) async {
    await pump(t, mouse: false);
    await drag(t, find.text('row a'), 105);
    expect(items, ['a', 'b', 'c']);
    await drag(t, find.byKey(const ValueKey('grip a')), 105);
    expect(items, ['b', 'c', 'a']);
  });
}
