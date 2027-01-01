// A RawReorderableList in a RawDragArea: its items go to the other targets of the
// page too.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Page extends StatefulWidget {
  const _Page({this.isInArea = true});

  final bool isInArea;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  List<String> items = ['a', 'b', 'c', 'd', 'e'];
  List<String> selected = const [];
  final bin = <String>[];
  final moves = <(int, int)>[];
  bool isOpen = true, hasList = true, reorders = true, hasCard = false;
  int drops = 0, builds = 0;

  void change(VoidCallback to) => setState(to);

  @override
  Widget build(BuildContext context) {
    builds++;
    final list = RawReorderableList<String>(
      items: items,
      labelOf: (item) => 'Item $item',
      dragWithMouse: true,
      onReorder: (from, to) {
        moves.add((from, to));
        if (reorders) setState(() => items.insert(to, items.removeAt(from)));
      },
      proxyDecorator: (child, index, animation) =>
          Semantics(label: 'lifted', child: child),
      feedbackBuilder: !hasCard
          ? null
          : (context, drag) => SizedBox(
              width: 80,
              height: 30,
              child: Text('${drag.taken} +${drag.items.length}'),
            ),
      itemBuilder: (context, item, reorder) => SizedBox(
        height: 50,
        child: Row(
          children: [
            Expanded(child: _Counted(item)),
            RawButton(
              onPressed: () {},
              builder: (context, states, _) => Text('open $item'),
            ),
            reorder.handle(
              SizedBox(width: 40, height: 40, child: Text('=$item')),
            ),
          ],
        ),
      ),
    );
    final page = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 300, child: hasList ? list : null),
        const SizedBox(width: 100),
        SizedBox(
          width: 200,
          height: 100,
          child: !widget.isInArea
              ? null
              : RawDragTarget<String>(
                  label: 'Bin',
                  onWillAccept: (_) => isOpen,
                  onAccept: (drag) => setState(() {
                    drops++;
                    bin.addAll(drag.items);
                    items.removeWhere(drag.items.contains);
                  }),
                  builder: (context, drag) =>
                      Text(drag == null ? 'Bin' : 'Bin <${drag.items.length}'),
                ),
        ),
      ],
    );
    return widget.isInArea
        ? RawDragArea(selected: selected, child: page)
        : page;
  }
}

// An item that knows how often it was made.
class _Counted extends StatefulWidget {
  const _Counted(this.item);

  final String item;

  static int made = 0;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    _Counted.made++;
  }

  @override
  Widget build(BuildContext context) => Text(widget.item);
}

Future<_PageState> _open(WidgetTester tester, {bool isInArea = true}) async {
  await tester.pumpWidget(harness(_Page(isInArea: isInArea)));
  return tester.state<_PageState>(find.byType(_Page));
}

Future<TestGesture> _take(
  WidgetTester tester,
  String what, {
  PointerDeviceKind kind = PointerDeviceKind.mouse,
}) async {
  final pointer = await tester.startGesture(
    tester.getCenter(find.text(what)),
    kind: kind,
  );
  await tester.pump(
    Duration(milliseconds: kind == PointerDeviceKind.touch ? 600 : 0),
  );
  await pointer.moveBy(const Offset(0, 8));
  await tester.pump();
  return pointer;
}

Future<void> _to(WidgetTester tester, TestGesture pointer, Offset at) async {
  await pointer.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 16));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _altEnter(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.pump();
}

List<String> _drawn(WidgetTester tester) {
  final items = [
    'a',
    'b',
    'c',
    'd',
    'e',
  ].where((item) => find.text(item).evaluate().isNotEmpty).toList();
  double top(String item) => tester.getTopLeft(find.text(item)).dy;
  return items..sort((a, b) => top(a).compareTo(top(b)));
}

void main() {
  const bin = Offset(480, 40);
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('an item goes into the bin, and the others close up '
        '(${kind.name})', (tester) async {
      final page = await _open(tester);
      final pointer = await _take(tester, 'b', kind: kind);
      await _to(tester, pointer, bin);
      expect(find.text('Bin <1'), findsOneWidget);
      // It goes sideways too, and its room is gone.
      expect(tester.getCenter(find.text('b')).dx, greaterThan(300));
      expect(tester.getTopLeft(find.text('c')).dy, lessThan(70));
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.bin, ['b']);
      expect(page.moves, isEmpty);
      expect(_drawn(tester), ['a', 'c', 'd', 'e']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('and to another place in the list (${kind.name})', (
      tester,
    ) async {
      final page = await _open(tester);
      final pointer = await _take(tester, 'b', kind: kind);
      await _to(tester, pointer, bin);
      await _to(tester, pointer, tester.getCenter(find.text('d')));
      expect(find.text('Bin'), findsOneWidget);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.drops, 0);
      expect(page.moves, hasLength(1));
      expect(_drawn(tester), page.items);
      expect(page.items, isNot(['a', 'b', 'c', 'd', 'e']));
    });
  }

  testWidgets('all that is selected goes along', (tester) async {
    final page = await _open(tester);
    page.change(() => page.selected = ['a', 'b', 'd']);
    await tester.pump();
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    expect(find.text('Bin <3'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.bin, ['a', 'b', 'd']);
    expect(page.drops, 1);
    expect(_drawn(tester), ['c', 'e']);
  });

  testWidgets(
    'and stands together in the list, each move counted after the one '
    'before',
    (tester) async {
      final page = await _open(tester);
      page.change(() => page.selected = ['a', 'd']);
      await tester.pump();
      final pointer = await _take(tester, 'a');
      await _to(tester, pointer, const Offset(50, 125));
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.items, ['b', 'c', 'a', 'd', 'e']);
      expect(_drawn(tester), page.items);
    },
  );

  testWidgets('outside the list it is narrower, and beside the pointer', (
    tester,
  ) async {
    await _open(tester);
    Rect held() => tester.getRect(
      find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'lifted',
      ),
    );
    final pointer = await _take(tester, '=b');
    expect(held().width, 300);
    await _to(tester, pointer, bin);
    expect(held().width, 240);
    expect(held().topLeft, bin + const Offset(12, 10));
    await _to(tester, pointer, const Offset(250, 125));
    expect(held().width, 300);
    expect(held().contains(const Offset(250, 125)), isTrue);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  for (final isInArea in [true, false]) {
    testWidgets('a card of its own goes along, in an area: $isInArea', (
      tester,
    ) async {
      final page = await _open(tester, isInArea: isInArea);
      page.change(() {
        page.hasCard = true;
        if (isInArea) page.selected = ['b', 'c'];
      });
      await tester.pump();
      final pointer = await _take(tester, 'b');
      await _to(tester, pointer, const Offset(100, 175));
      final card = find.text(isInArea ? 'b +2' : 'b +1');
      expect(
        tester.getRect(card).inflate(30).contains(const Offset(100, 175)),
        isTrue,
      );
      expect(find.text('open b'), findsNothing);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(page.moves, isNotEmpty);
      expect(_drawn(tester), page.items);
    });
  }

  testWidgets(
    'where nothing takes it, it goes home, and the others make room',
    (tester) async {
      final page = await _open(tester);
      page.change(() => page.isOpen = false);
      await tester.pump();
      final pointer = await _take(tester, 'b');
      await _to(tester, pointer, bin);
      expect(find.text('Bin <1'), findsNothing);
      final there = tester.getCenter(find.text('b')).dx;
      await pointer.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final onItsWay = tester.getCenter(find.text('b')).dx;
      expect(onItsWay, inExclusiveRange(150, there));
      await tester.pumpAndSettle();
      expect(page.moves, isEmpty);
      expect(page.drops, 0);
      expect(_drawn(tester), ['a', 'b', 'c', 'd', 'e']);
      expect(tester.getTopLeft(find.text('c')).dy, greaterThan(99));
    },
  );

  testWidgets('Escape and a list that goes away end it', (tester) async {
    final page = await _open(tester);
    var pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await pointer.up();
    await tester.pumpAndSettle();
    expect(_drawn(tester), ['a', 'b', 'c', 'd', 'e']);

    pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    page.change(() => page.items.remove('e'));
    await tester.pump();
    await tester.pump();
    await pointer.moveBy(const Offset(4, 4));
    await tester.pump();
    await pointer.up();
    await tester.pumpAndSettle();
    expect(_drawn(tester), ['a', 'b', 'c', 'd']);

    pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    page.change(() => page.hasList = false);
    await tester.pump();
    await pointer.moveBy(const Offset(4, 4));
    await tester.pump();
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.drops, 0);
    expect(page.moves, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the page is not built again while an item moves', (
    tester,
  ) async {
    final page = await _open(tester);
    final pointer = await _take(tester, 'b');
    final builds = page.builds, made = _Counted.made;
    for (var i = 0; i < 20; i++) {
      await pointer.moveBy(Offset(i.isEven ? 30 : -10, 6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(page.builds, builds);
    expect(_Counted.made, made);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  group('with the keyboard', () {
    Future<_PageState> take(WidgetTester tester, String item) async {
      final page = await _open(tester);
      Focus.of(tester.element(find.text('open $item'))).requestFocus();
      await tester.pump();
      await _altEnter(tester);
      return page;
    }

    bool isOn(WidgetTester tester, String what) =>
        Focus.of(tester.element(find.text(what))).hasPrimaryFocus;

    testWidgets('Alt+Enter takes an item into the bin, and the focus goes on', (
      tester,
    ) async {
      final page = await take(tester, 'b');
      expect(find.bySemanticsLabel(RegExp('lifted')), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Bin <1'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page.bin, ['b']);
      expect(isOn(tester, 'open c'), isTrue);
    });

    testWidgets('the arrows move it in the list, and it is put there', (
      tester,
    ) async {
      final page = await take(tester, 'b');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      // It glides there.
      expect(tester.getTopLeft(find.text('b')).dy, closeTo(65, 3));
      await tester.pumpAndSettle();
      expect(_drawn(tester), ['a', 'c', 'b', 'd', 'e']);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(page.moves, isEmpty);
      await _key(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(page.moves, [(1, 3)]);
      expect(_drawn(tester), ['a', 'c', 'd', 'b', 'e']);
      expect(page.items, ['a', 'c', 'd', 'b', 'e']);
      expect(isOn(tester, 'open b'), isTrue);
    });

    testWidgets('Escape brings it back from the bin', (tester) async {
      final page = await take(tester, 'b');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Bin <1'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Bin'), findsOneWidget);
      expect(_drawn(tester), ['a', 'b', 'c', 'd', 'e']);
      expect(page.moves, isEmpty);
      expect(isOn(tester, 'open b'), isTrue);
    });

    testWidgets('Space on the handle takes it, and leaving it puts it down', (
      tester,
    ) async {
      final page = await _open(tester);
      Focus.of(tester.element(find.text('=b'))).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.space);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_drawn(tester), ['b', 'a', 'c', 'd', 'e']);
      Focus.of(tester.element(find.text('open d'))).requestFocus();
      await tester.pumpAndSettle();
      expect(page.moves, [(1, 0)]);
      expect(isOn(tester, 'open d'), isTrue);
    });

    testWidgets('a list alone hears neither', (tester) async {
      final page = await _open(tester, isInArea: false);
      Focus.of(tester.element(find.text('=b'))).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.space);
      await _altEnter(tester);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_drawn(tester), ['a', 'b', 'c', 'd', 'e']);
      expect(find.bySemanticsLabel(RegExp('lifted')), findsNothing);
      expect(page.moves, isEmpty);
    });
  });

  testWidgets(
    'a screen reader takes an item, hears each place and puts it there',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final page = await _open(tester);
      SemanticsNode node(String item) {
        var at = tester.getSemantics(find.text('=$item'));
        while (at.getSemanticsData().customSemanticsActionIds?.isEmpty ??
            true) {
          final data = at.getSemanticsData();
          if (data.hasAction(SemanticsAction.increase)) return at;
          at = at.parent!;
        }
        return at;
      }

      final owner = semanticsOwner();
      final takes = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Pick up'),
      );
      final b = node('b');
      expect(b.getSemanticsData().customSemanticsActionIds, contains(takes));
      expect(b.getSemanticsData().customSemanticsActionIds, hasLength(5));
      owner.performAction(b.id, SemanticsAction.customAction, takes);
      await tester.pump();
      await tester.pump();
      expect(node('b').getSemanticsData().value, '2 of 5');
      expect(node('b').getSemanticsData().increasedValue, '3 of 5');
      owner.performAction(node('b').id, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(node('b').getSemanticsData().value, '3 of 5');
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page.items, ['a', 'c', 'b', 'd', 'e']);
      semantics.dispose();
    },
  );

  testWidgets('an item keeps its state as it goes to another place', (
    tester,
  ) async {
    await _open(tester, isInArea: false);
    final made = _Counted.made;
    Focus.of(tester.element(find.text('open b'))).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
    expect(_drawn(tester), ['a', 'c', 'b', 'd', 'e']);
    expect(_Counted.made, made);
  });

  testWidgets('a mouse lifts an item by its handle as soon as it moves', (
    tester,
  ) async {
    await _open(tester, isInArea: false);
    final pointer = await tester.startGesture(
      tester.getCenter(find.text('=b')),
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveBy(const Offset(0, 2));
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('lifted')), findsNothing);
    expect(
      find.ancestor(
        of: find.text('b'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.label == 'lifted',
        ),
      ),
      findsOneWidget,
    );
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a move that the app refuses brings the item home', (
    tester,
  ) async {
    final page = await _open(tester, isInArea: false);
    page.reorders = false;
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, const Offset(50, 190));
    expect(tester.getTopLeft(find.text('c')).dy, lessThan(70));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.moves, hasLength(1));
    expect(_drawn(tester), ['a', 'b', 'c', 'd', 'e']);
    expect(tester.getTopLeft(find.text('c')).dy, greaterThan(99));
  });

  testWidgets('nothing jumps as an item is let go of while the others glide', (
    tester,
  ) async {
    await _open(tester, isInArea: false);
    final pointer = await _take(tester, 'a');
    await pointer.moveTo(const Offset(50, 130));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    var was = tester.getTopLeft(find.text('c')).dy;
    await pointer.up();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      final now = tester.getTopLeft(find.text('c')).dy;
      expect((now - was).abs(), lessThan(6), reason: 'frame $i');
      was = now;
    }
    await tester.pumpAndSettle();
    expect(_drawn(tester), ['b', 'c', 'a', 'd', 'e']);
  });

  testWidgets('under Reduce Motion the others are there at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        const RawMotionScope(
          mode: RawMotionMode.off,
          child: _Page(isInArea: false),
        ),
      ),
    );
    final pointer = await _take(tester, 'a');
    await pointer.moveTo(const Offset(50, 130));
    await tester.pump();
    await tester.pump();
    final there = tester.getTopLeft(find.text('b')).dy;
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getTopLeft(find.text('b')).dy, there);
    await pointer.up();
    await tester.pumpAndSettle();
  });
}
