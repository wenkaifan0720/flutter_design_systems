// The cards of a board that go to other places of the page round it.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A board with a bin beside it.
class _Page extends StatefulWidget {
  const _Page({
    this.chosen = const {},
    this.keeps = false,
    this.hasBoard = true,
    this.more = 0,
    this.assigns = false,
    this.hasCard = false,
  });

  final Set<String> chosen;
  // The bin only looks at the cards.
  final bool keeps;
  final bool hasBoard;
  // Cards more in the first column.
  final int more;
  // Each card takes another one too.
  final bool assigns;
  // A card of its own goes along.
  final bool hasCard;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late final lists = {
    'Open': ['a', 'b', 'c', for (var i = 0; i < widget.more; i++) 'more $i'],
    'Done': ['x', 'y'],
  };
  final moves = <RawBoardMove<String>>[];
  final binned = <List<String>>[];
  final onCards = <(String, String)>[];
  final targets = <String, bool>{};
  int cardsMade = 0;

  void change(VoidCallback what) => setState(what);

  @override
  Widget build(BuildContext context) => RawDragArea(
    selected: widget.chosen,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RawDragTarget<String>(
          label: 'Bin',
          onAccept: (drag) => setState(() {
            binned.add(drag.items);
            if (widget.keeps) return;
            for (final list in lists.values) {
              list.removeWhere(drag.items.contains);
            }
          }),
          builder: (context, drag) => SizedBox(
            width: 120,
            height: 400,
            child: Text(drag == null ? 'Bin' : 'Bin <${drag.items.length}'),
          ),
        ),
        const SizedBox(width: 120),
        Expanded(
          child: !widget.hasBoard
              ? const SizedBox()
              : RawBoard<String>(
                  columns: [
                    for (final MapEntry(:key, :value) in lists.entries)
                      RawBoardColumn(id: key, label: key, items: [...value]),
                  ],
                  columnWidth: 200,
                  columnSpacing: 0,
                  itemSpacing: 0,
                  labelOf: (item) => item,
                  feedbackBuilder: !widget.hasCard
                      ? null
                      : (context, drag) => drag.items.length == 1
                            ? null
                            : SizedBox(
                                width: 80,
                                height: 30,
                                child: Text(
                                  '${drag.taken} +${drag.items.length}',
                                ),
                              ),
                  itemBuilder: (context, item, details) {
                    final card = _Card(
                      item,
                      isHeld: details.isDragged,
                      onMade: () => cardsMade++,
                    );
                    return widget.assigns
                        ? RawDragTarget<String>(
                            label: 'on $item',
                            onWillAccept: (drag) => !drag.items.contains(item),
                            onAccept: (drag) =>
                                onCards.add((drag.items.single, item)),
                            builder: (context, drag) => card,
                          )
                        : card;
                  },
                  columnBuilder: (context, column, cards) {
                    targets[column.column.label] = column.isTarget;
                    return Column(
                      children: [
                        SizedBox(height: 30, child: Text(column.column.label)),
                        Expanded(child: cards),
                      ],
                    );
                  },
                  onMove: (move) => setState(() {
                    moves.add(move);
                    lists[move.from.column]!.removeAt(move.from.index);
                    lists[move.to.column]!.insert(move.to.index, move.item);
                  }),
                ),
        ),
      ],
    ),
  );
}

class _Card extends StatefulWidget {
  const _Card(this.name, {required this.isHeld, required this.onMade});

  final String name;
  final bool isHeld;
  final VoidCallback onMade;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  @override
  void initState() {
    super.initState();
    widget.onMade();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 50,
    child: Text(widget.isHeld ? '${widget.name} held' : widget.name),
  );
}

Future<_PageState> _open(
  WidgetTester tester,
  _Page page, {
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(harness(page, textDirection: direction));
  await tester.pump();
  return tester.state<_PageState>(find.byType(_Page));
}

Future<TestGesture> _take(
  WidgetTester tester,
  String card, {
  PointerDeviceKind kind = PointerDeviceKind.mouse,
}) async {
  final pointer = await tester.startGesture(
    tester.getCenter(find.text(card)),
    kind: kind,
  );
  if (kind == PointerDeviceKind.touch) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  await pointer.moveBy(const Offset(4, 4));
  await tester.pump();
  return pointer;
}

Future<void> _to(WidgetTester tester, TestGesture pointer, Offset at) async {
  await pointer.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 16));
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

Future<void> _focus(WidgetTester tester, String card) async {
  Focus.of(tester.element(find.text(card))).requestFocus();
  await tester.pump();
}

bool _hasFocus(WidgetTester tester, String card) =>
    Focus.of(tester.element(find.text(card))).hasPrimaryFocus;

RawBoardMove<String> _move(String card, String from, int i, String to, int j) =>
    RawBoardMove(
      item: card,
      from: RawBoardPlace(from, i),
      to: RawBoardPlace(to, j),
    );

void main() {
  const bin = Offset(60, 200), between = Offset(165, 300);

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a card goes into the bin (${kind.name})', (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(tester, 'b', kind: kind);
      expect(page.targets['Open'], isTrue);
      await _to(tester, pointer, bin);
      expect(find.text('Bin <1'), findsOneWidget);
      expect(page.targets['Open'], isFalse);
      // The cards close up behind it.
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester.getTopLeft(find.text('c')).dy -
            tester.getTopLeft(find.text('a')).dy,
        50,
      );
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.binned, [
        ['b'],
      ]);
      expect(page.moves, isEmpty);
      expect(page.lists['Open'], ['a', 'c']);
      expect(find.textContaining('held'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('outside the board it is narrower, and beside the pointer', (
    tester,
  ) async {
    await _open(tester, const _Page());
    // The one under the pointer, not the one in its column.
    Rect held() => tester.getRect(find.text('b held').last);
    final pointer = await _take(tester, 'b');
    expect(held().width, 280);
    await _to(tester, pointer, const Offset(300, 150));
    expect(held().width, 280);
    await _to(tester, pointer, bin);
    await tester.pump(const Duration(milliseconds: 200));
    expect(held().width, 240);
    expect(held().topLeft, bin + const Offset(12, 10));
    await _to(tester, pointer, const Offset(300, 150));
    await tester.pump(const Duration(milliseconds: 200));
    expect(held().width, 280);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a card of its own goes along', (tester) async {
    final page = await _open(
      tester,
      const _Page(chosen: {'b', 'x'}, hasCard: true),
    );
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    expect(tester.getRect(find.text('b +2')).inflate(5).contains(bin), isTrue);
    expect(find.text('b held'), findsNothing);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(find.text('b +2'), findsNothing);
    expect(page.binned.single, unorderedEquals(['b', 'x']));
  });

  testWidgets('a builder that returns null leaves it to the card', (
    tester,
  ) async {
    await _open(tester, const _Page(hasCard: true));
    final pointer = await _take(tester, 'b');
    expect(find.text('b +1'), findsNothing);
    await _to(tester, pointer, bin);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getSize(find.text('b held').last).width, 240);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a card goes to another column as on a board alone', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    await _to(tester, pointer, tester.getCenter(find.text('y')));
    expect(find.text('Bin'), findsOneWidget);
    expect(page.targets['Done'], isTrue);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.moves, hasLength(1));
    expect(page.moves.single.item, 'b');
    expect(page.moves.single.to.column, 'Done');
    expect(page.binned, isEmpty);
  });

  testWidgets('one that is let go of where nothing is goes home', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, between);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.moves, isEmpty);
    expect(page.binned, isEmpty);
    expect(find.text('b'), findsOneWidget);
    expect(page.lists['Open'], ['a', 'b', 'c']);
  });

  testWidgets('Escape brings it back from over the bin', (tester) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    await _key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Bin'), findsOneWidget);
    expect(find.text('b'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.binned, isEmpty);
  });

  testWidgets('a card that the app keeps is in its place again', (
    tester,
  ) async {
    final page = await _open(tester, const _Page(keeps: true));
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.binned, hasLength(1));
    expect(
      tester.getTopLeft(find.text('b')).dy,
      tester.getTopLeft(find.text('a')).dy + 50,
    );
  });

  testWidgets('the selected cards go into the bin together', (tester) async {
    final page = await _open(tester, const _Page(chosen: {'x', 'a'}));
    final pointer = await _take(tester, 'a');
    expect(find.text('x held'), findsOneWidget);
    await _to(tester, pointer, bin);
    expect(find.text('Bin <2'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.binned, [
      ['x', 'a'],
    ]);
  });

  testWidgets('and to a column, one after the other, each counted after the '
      'one before', (tester) async {
    final page = await _open(tester, const _Page(chosen: {'c', 'a', 'y'}));
    final pointer = await _take(tester, 'a');
    // Before x.
    await _to(
      tester,
      pointer,
      tester.getTopLeft(find.text('x')) + const Offset(10, 2),
    );
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.lists, {
      'Open': ['b'],
      'Done': ['a', 'c', 'y', 'x'],
    });
    expect(page.moves, [
      _move('a', 'Open', 0, 'Done', 0),
      _move('c', 'Open', 1, 'Done', 1),
      _move('y', 'Done', 3, 'Done', 2),
    ]);
  });

  testWidgets('one that is not selected goes alone', (tester) async {
    final page = await _open(tester, const _Page(chosen: {'a', 'c'}));
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    expect(find.text('Bin <1'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.lists['Open'], ['a', 'c']);
  });

  for (final direction in TextDirection.values) {
    testWidgets('the keys go past the first column to the bin '
        '(${direction.name})', (tester) async {
      final page = await _open(tester, const _Page(), direction: direction);
      final out = direction == TextDirection.ltr
          ? LogicalKeyboardKey.arrowLeft
          : LogicalKeyboardKey.arrowRight;
      final back = direction == TextDirection.ltr
          ? LogicalKeyboardKey.arrowRight
          : LogicalKeyboardKey.arrowLeft;
      await _focus(tester, 'b');
      await _key(tester, LogicalKeyboardKey.space);
      await _key(tester, back);
      expect(page.targets['Done'], isTrue);
      await _key(tester, out);
      expect(page.targets['Open'], isTrue);
      await _key(tester, out);
      expect(find.text('Bin <1'), findsOneWidget);
      expect(page.targets['Open'], isFalse);
      expect(_hasFocus(tester, 'b held'), isTrue);
      // Back on the board, and out again.
      await _key(tester, back);
      expect(find.text('Bin'), findsOneWidget);
      expect(page.targets['Open'], isTrue);
      await _key(tester, out);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page.binned, [
        ['b'],
      ]);
      expect(_hasFocus(tester, 'c'), isTrue);
    });
  }

  testWidgets('a card that the keyboard takes keeps its state', (tester) async {
    final page = await _open(tester, const _Page());
    final made = page.cardsMade;
    await _focus(tester, 'b');
    await _key(tester, LogicalKeyboardKey.space);
    await _key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(page.cardsMade, made);
  });

  testWidgets('a screen reader takes a card to the bin', (tester) async {
    final handle = tester.ensureSemantics();
    final page = await _open(tester, const _Page());
    SemanticsNode node() => tester.getSemantics(
      find.ancestor(
        of: find.textContaining(RegExp(r'^c( held)?$')),
        matching: find.byType(RawButton),
      ),
    );
    final ids = node().getSemanticsData().customSemanticsActionIds!;
    final actions = [for (final id in ids) CustomSemanticsAction.getAction(id)];
    expect(
      [for (final action in actions) action!.label],
      ['Pick up', 'Move to Done'],
    );
    Future<void> perform(SemanticsAction what, [Object? arguments]) async {
      semanticsOwner().performAction(node().id, what, arguments);
      await tester.pump();
      await tester.pump();
    }

    await perform(
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(actions.first!),
    );
    expect(node().getSemanticsData().value, 'Open, 3 of 3');
    expect(node().getSemanticsData().increasedValue, 'Done, 1 of 3');
    await perform(SemanticsAction.increase);
    expect(node().getSemanticsData().value, 'Done, 1 of 3');
    await perform(SemanticsAction.decrease);
    expect(node().getSemanticsData().value, 'Open, 3 of 3');
    await perform(SemanticsAction.decrease);
    await perform(SemanticsAction.decrease);
    expect(node().getSemanticsData().value, 'Open, 1 of 3');
    expect(node().getSemanticsData().decreasedValue, 'Bin');
    await perform(SemanticsAction.decrease);
    expect(node().getSemanticsData().value, 'Bin');
    await perform(SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(page.binned, [
      ['c'],
    ]);
    handle.dispose();
  });

  testWidgets('a place on a card keeps still under the pointer', (
    tester,
  ) async {
    final page = await _open(tester, const _Page(assigns: true));
    final pointer = await _take(tester, 'a');
    final there = tester.getCenter(find.text('c'));
    await _to(tester, pointer, there);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getCenter(find.text('c')), there);
    }
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.onCards, [('a', 'c')]);
    expect(page.moves, isEmpty);
    expect(page.lists['Open'], ['a', 'b', 'c']);
  });

  testWidgets('a long column scrolls under a held card', (tester) async {
    await _open(tester, const _Page(more: 30));
    final pointer = await _take(tester, 'a');
    await _to(tester, pointer, const Offset(300, 592));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // At the board's own pace: at most 660 a second.
    final list = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .firstWhere((list) => list.position.axis == Axis.vertical);
    expect(list.position.pixels, inInclusiveRange(200, 660));
    await pointer.cancel();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the board goes away with a card in hand', (tester) async {
    await _open(tester, const _Page());
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    await tester.pumpWidget(harness(const _Page(hasBoard: false)));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('held'), findsNothing);
    expect(find.text('Bin'), findsOneWidget);
    await pointer.moveBy(const Offset(4, 4));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the app takes the card away while it is over the bin', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'b');
    await _to(tester, pointer, bin);
    page.change(() => page.lists['Open']!.remove('b'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Bin'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.binned, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
