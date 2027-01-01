// Events on a schedule that are moved and made longer, with a mouse, a finger,
// the keyboard and a screen reader.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// From one line of a day to another.
typedef _Slot = ({int day, int start, int end});

class _Event {
  _Event(this.name, [this.slot]);

  final String name;
  // Null for one that waits in the list.
  _Slot? slot;
}

// A list of tasks, a schedule with three days on a page, and a bin.
class _Page extends StatefulWidget {
  const _Page({
    this.chosen = const {},
    this.direction = TextDirection.ltr,
    this.textScale = 1,
    this.hasSchedule = true,
    this.turns = true,
  });

  final Set<String> chosen;
  final TextDirection direction;
  final double textScale;
  final bool hasSchedule;
  final bool turns;

  @override
  State<_Page> createState() => _PageState();
}

const _days = 3, _lines = 20, _dayWidth = 150.0;

class _PageState extends State<_Page> {
  final lunch = _Event('Lunch', (day: 0, start: 2, end: 4));
  final call = _Event('Call', (day: 1, start: 2, end: 3));
  final task = _Event('Task');
  late final events = [lunch, call];
  final binned = <String>[];
  final pressed = <String>[];
  final turned = <AxisDirection>[];
  final accepted = <(String, _Slot)>[];
  final list = ScrollController();
  // The day that takes nothing.
  int? locked;
  bool takesTasks = true;
  int page = 0, builds = 0;
  RawDragEdge? edge;
  _Event? drawn;
  Drag? drawing;

  double get line => 40 * widget.textScale;
  bool get rtl => widget.direction == TextDirection.rtl;

  void change(VoidCallback what) => setState(what);

  @override
  void dispose() {
    list.dispose();
    super.dispose();
  }

  _Slot? placeAt(RawDrag<_Event> drag, Offset at) {
    final column = (rtl ? _days * _dayWidth - at.dx : at.dx) ~/ _dayWidth;
    final day = page * _days + column.clamp(0, _days - 1);
    final to = ((at - drag.grab).dy / line).round();
    final now = drag.taken.slot;
    if (day == locked) return null;
    return switch (drag.edge) {
      RawDragEdge.start => (
        day: now!.day,
        start: to.clamp(0, now.end - 1),
        end: now.end,
      ),
      RawDragEdge.end => (
        day: now!.day,
        start: now.start,
        end: to.clamp(now.start + 1, _lines),
      ),
      null => _from(day, to, now == null ? 2 : now.end - now.start),
    };
  }

  _Slot _from(int day, int start, int length) {
    final from = start.clamp(0, _lines - length);
    return (day: day, start: from, end: from + length);
  }

  _Slot? nextPlace(RawDrag<_Event> drag, _Slot? from, AxisDirection way) {
    final at = from ?? drag.taken.slot;
    if (at == null) return (day: page * _days, start: 0, end: 2);
    final down = switch (way) {
      AxisDirection.up => -1,
      AxisDirection.down => 1,
      _ => 0,
    };
    final on = switch (way) {
      AxisDirection.left => rtl ? 1 : -1,
      AxisDirection.right => rtl ? -1 : 1,
      _ => 0,
    };
    final to = switch (drag.edge) {
      RawDragEdge.start => (day: at.day, start: at.start + down, end: at.end),
      RawDragEdge.end => (day: at.day, start: at.start, end: at.end + down),
      null => (day: at.day + on, start: at.start + down, end: at.end + down),
    };
    final isThere =
        to != at &&
        to.day >= 0 &&
        to.day != locked &&
        to.start >= 0 &&
        to.end <= _lines &&
        to.end > to.start;
    return isThere ? to : null;
  }

  Rect? rectOf(_Slot slot) {
    final column = slot.day - page * _days;
    if (column < 0 || column >= _days) return null;
    return Rect.fromLTRB(
      (rtl ? _days - 1 - column : column) * _dayWidth,
      slot.start * line,
      (rtl ? _days - column : column + 1) * _dayWidth,
      slot.end * line,
    );
  }

  Widget event(_Event event, {required bool isOnSchedule}) =>
      RawDraggable<_Event>(
        key: ValueKey(event.name),
        data: event,
        label: event.name,
        edges: isOnSchedule
            ? const {RawDragEdge.start, RawDragEdge.end}
            : const {},
        onPressed: () => pressed.add(event.name),
        feedbackBuilder: (context, drag) =>
            Text('carries ${drag.items.length}'),
        builder: (context, states) => SizedBox(
          height: isOnSchedule ? null : 40,
          child: Stack(
            children: [
              Text(
                states.contains(WidgetState.dragged)
                    ? '${event.name} away'
                    : event.name,
              ),
              if (isOnSchedule) ...[
                const Positioned(
                  top: 0,
                  left: 60,
                  right: 0,
                  height: 12,
                  child: RawDragHandle(
                    edge: RawDragEdge.start,
                    child: SizedBox.expand(key: ValueKey('start')),
                  ),
                ),
                const Positioned(
                  bottom: 0,
                  left: 60,
                  right: 0,
                  height: 12,
                  child: RawDragHandle(
                    edge: RawDragEdge.end,
                    child: SizedBox.expand(key: ValueKey('end')),
                  ),
                ),
              ],
            ],
          ),
        ),
      );

  Widget schedule(BuildContext context) => RawDragPlaces<_Event, _Slot>(
    label: 'This week',
    placeAt: placeAt,
    nextPlace: nextPlace,
    rectOf: rectOf,
    placeLabel: (slot) => 'Day ${slot.day}, ${slot.start} to ${slot.end}',
    onWillAccept: (drag) => takesTasks || drag.taken.slot != null,
    onAccept: (drag, slot) => setState(() {
      accepted.add((drag.taken.name, slot));
      final down = slot.start - (drag.taken.slot?.start ?? slot.start);
      for (final event in drag.items) {
        if (event == drag.taken) {
          event.slot = slot;
        } else if (event.slot case final old?) {
          event.slot = (
            day: old.day,
            start: old.start + down,
            end: old.end + down,
          );
        }
        if (!events.contains(event)) events.add(event);
      }
    }),
    onTurnPage: !widget.turns
        ? null
        : (way) => setState(() {
            turned.add(way);
            if (way == AxisDirection.right) page++;
            if (way == AxisDirection.left && page > 0) page--;
          }),
    builder: (context, drag, slot) {
      builds++;
      edge = drag?.edge;
      return Listener(
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: _days * _dayWidth,
          height: _lines * line,
          child: Stack(
            children: [
              for (final it in {...events, ...?drag?.items})
                if ((it == drag?.taken ? slot : null) ?? it.slot case final at?
                    when rectOf(at) != null)
                  Positioned.fromRect(
                    rect: rectOf(at)!,
                    child: event(it, isOnSchedule: true),
                  ),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.direction,
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(800, 400),
        textScaler: TextScaler.linear(widget.textScale),
      ),
      child: RawDragArea(
        selected: [
          for (final event in events)
            if (widget.chosen.contains(event.name)) event,
        ],
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150,
              child: Column(
                children: [
                  if (!events.contains(task)) event(task, isOnSchedule: false),
                ],
              ),
            ),
            SizedBox(
              width: _days * _dayWidth,
              child: !widget.hasSchedule
                  ? const Text('Closed')
                  : SingleChildScrollView(
                      controller: list,
                      child: Builder(builder: schedule),
                    ),
            ),
            const SizedBox(width: 50),
            RawDragTarget<_Event>(
              label: 'Bin',
              onAccept: (drag) => setState(() {
                binned.addAll([for (final event in drag.items) event.name]);
                events.removeWhere(drag.items.contains);
              }),
              builder: (context, drag) => SizedBox(
                width: 100,
                height: 200,
                child: Text(drag == null ? 'Bin' : 'Bin <${drag.items.length}'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<_PageState> _open(WidgetTester tester, _Page page) async {
  tester.view
    ..physicalSize = const Size(800, 400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(harness(page));
  return tester.state<_PageState>(find.byType(_Page));
}

Finder _event(String name) => find.byKey(ValueKey(name));

Finder _handle(String event, String edge) =>
    find.descendant(of: _event(event), matching: find.byKey(ValueKey(edge)));

// Takes what is at [at].
Future<TestGesture> _take(
  WidgetTester tester,
  Offset at, {
  PointerDeviceKind kind = PointerDeviceKind.mouse,
  bool holds = true,
}) async {
  final pointer = await tester.startGesture(at, kind: kind);
  if (kind == PointerDeviceKind.touch && holds) {
    await tester.pump(const Duration(milliseconds: 600));
  }
  await pointer.moveBy(const Offset(0, 8));
  await tester.pump();
  return pointer;
}

Future<void> _moveTo(
  WidgetTester tester,
  TestGesture pointer,
  Offset at,
) async {
  await pointer.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 16));
}

Future<void> _moveBy(
  WidgetTester tester,
  TestGesture pointer,
  Offset by,
) async {
  await pointer.moveBy(by);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 16));
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

Future<void> _withShift(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await _key(tester, key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}

FocusNode _node(WidgetTester tester, String event) => Focus.of(
  tester.element(
    find.descendant(of: _event(event), matching: find.byType(Stack)),
  ),
);

Future<void> _focus(WidgetTester tester, String event) async {
  _node(tester, event).requestFocus();
  await tester.pump();
}

void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('an event is moved by its middle (${kind.name})', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      final middle = tester.getCenter(_event('Lunch'));
      final pointer = await _take(tester, middle, kind: kind);
      expect(find.text('carries 1'), findsOneWidget);
      // It starts where its top is, and not where the pointer is.
      await _moveTo(tester, pointer, middle + const Offset(_dayWidth, 85));
      expect(find.text('Lunch away'), findsOneWidget);
      expect(
        tester.getTopLeft(_event('Lunch')),
        const Offset(150 + _dayWidth, 160),
      );
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.accepted, [('Lunch', (day: 1, start: 4, end: 6))]);
      expect(find.text('carries 1'), findsNothing);
      expect(page.pressed, isEmpty);
    });

    testWidgets('its end is dragged by a handle (${kind.name})', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      final end = tester.getCenter(_handle('Lunch', 'end'));
      // A finger doesn't hold first.
      final pointer = await _take(tester, end, kind: kind, holds: false);
      expect(page.edge, RawDragEdge.end);
      expect(find.text('carries 1'), findsNothing);
      expect(find.text('Lunch away'), findsNothing);
      await _moveTo(tester, pointer, end + const Offset(0, 80));
      expect(tester.getSize(_event('Lunch')).height, 160);
      await pointer.up();
      await tester.pump();
      await tester.pump();
      expect(page.accepted, [('Lunch', (day: 0, start: 2, end: 6))]);
      expect(tester.getSize(_event('Lunch')).height, 160);
      expect(page.edge, isNull);
    });
  }

  testWidgets('its start is dragged, and its end stays', (tester) async {
    final page = await _open(tester, const _Page());
    final start = tester.getCenter(_handle('Lunch', 'start'));
    final pointer = await _take(tester, start);
    await _moveTo(tester, pointer, start - const Offset(0, 42));
    expect(tester.getRect(_event('Lunch')).top, 40);
    expect(tester.getRect(_event('Lunch')).bottom, 160);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.lunch.slot, (day: 0, start: 1, end: 4));
  });

  testWidgets('an edge stays in the schedule, also beside it', (tester) async {
    final page = await _open(tester, const _Page(turns: false));
    final end = tester.getCenter(_handle('Lunch', 'end'));
    final pointer = await _take(tester, end);
    // Over the bin, which takes an event and not its end.
    await _moveTo(tester, pointer, Offset(700, end.dy + 40));
    expect(find.text('Bin'), findsOneWidget);
    expect(tester.getSize(_event('Lunch')).height, 120);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.binned, isEmpty);
    expect(page.lunch.slot, (day: 0, start: 2, end: 5));
  });

  testWidgets('Escape gives the edge back its place', (tester) async {
    final page = await _open(tester, const _Page());
    final end = tester.getCenter(_handle('Lunch', 'end'));
    final pointer = await _take(tester, end);
    await _moveTo(tester, pointer, end + const Offset(0, 80));
    await _key(tester, LogicalKeyboardKey.escape);
    expect(tester.getSize(_event('Lunch')).height, 80);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.accepted, isEmpty);
  });

  testWidgets('the cursor of an edge stays as it is dragged', (tester) async {
    await _open(tester, const _Page());
    final end = tester.getCenter(_handle('Lunch', 'end'));
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    final pointer = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      pointer: 1,
    );
    await pointer.addPointer(location: end);
    await tester.pump();
    expect(cursor(), SystemMouseCursors.resizeUpDown);
    await pointer.down(end);
    await _moveTo(tester, pointer, const Offset(700, 300));
    expect(cursor(), SystemMouseCursors.resizeUpDown);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a click on a handle presses the event', (tester) async {
    final page = await _open(tester, const _Page());
    await tester.tapAt(tester.getCenter(_handle('Lunch', 'end')));
    await tester.pumpAndSettle();
    expect(page.pressed, ['Lunch']);
    expect(page.accepted, isEmpty);
  });

  testWidgets('a finger that moves at once on an event scrolls', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await tester.startGesture(
      tester.getTopLeft(_event('Lunch')) + const Offset(20, 30),
    );
    await pointer.moveBy(const Offset(0, -30));
    await pointer.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(page.list.offset, greaterThan(20));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.accepted, isEmpty);
  });

  testWidgets('a task from the list goes on the schedule', (tester) async {
    final page = await _open(tester, const _Page());
    final from = tester.getTopLeft(_event('Task')) + const Offset(10, 10);
    final pointer = await _take(tester, from);
    await _moveTo(tester, pointer, const Offset(150 + 160, 130));
    expect(_event('Task'), findsNWidgets(2));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.task.slot, (day: 1, start: 3, end: 5));
    expect(_event('Task'), findsOneWidget);
  });

  testWidgets('an event stays in the hand over the schedule', (tester) async {
    await _open(tester, const _Page());
    final from = tester.getTopLeft(_event('Lunch')) + const Offset(20, 30);
    final pointer = await _take(tester, from);
    final at = from + const Offset(_dayWidth + 10, 50);
    await _moveTo(tester, pointer, at);
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.getRect(find.text('carries 1')).inflate(1).contains(at),
      isTrue,
    );
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a day that takes nothing puts it back', (tester) async {
    final page = await _open(tester, const _Page());
    page.change(() => page.locked = 2);
    await tester.pump();
    final middle = tester.getCenter(_event('Lunch'));
    final pointer = await _take(tester, middle);
    await _moveTo(tester, pointer, middle + const Offset(2 * _dayWidth, 0));
    expect(tester.getTopLeft(_event('Lunch')), const Offset(150, 80));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.accepted, isEmpty);
    expect(find.text('Lunch'), findsOneWidget);
  });

  testWidgets('the selected events go along with the one in hand', (
    tester,
  ) async {
    final page = await _open(tester, const _Page(chosen: {'Lunch', 'Call'}));
    final middle = tester.getCenter(_event('Call'));
    final pointer = await _take(tester, middle);
    expect(find.text('carries 2'), findsOneWidget);
    await _moveTo(tester, pointer, middle + const Offset(0, 80));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.accepted, [('Call', (day: 1, start: 4, end: 5))]);
    expect(page.lunch.slot, (day: 0, start: 4, end: 6));
  });

  testWidgets('an edge is dragged of one event alone', (tester) async {
    final page = await _open(tester, const _Page(chosen: {'Lunch', 'Call'}));
    final end = tester.getCenter(_handle('Lunch', 'end'));
    final pointer = await _take(tester, end);
    await _moveTo(tester, pointer, end + const Offset(0, 40));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.lunch.slot, (day: 0, start: 2, end: 5));
    expect(page.call.slot, (day: 1, start: 2, end: 3));
  });

  for (final direction in TextDirection.values) {
    final onward = direction == TextDirection.ltr
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    testWidgets('the keys move it and make it longer (${direction.name})', (
      tester,
    ) async {
      final page = await _open(tester, _Page(direction: direction));
      await _focus(tester, 'Lunch');
      await _key(tester, LogicalKeyboardKey.space);
      await _key(tester, onward);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _withShift(tester, LogicalKeyboardKey.arrowDown);
      await _withShift(tester, LogicalKeyboardKey.arrowDown);
      await _withShift(tester, LogicalKeyboardKey.arrowUp);
      // Nothing beside it gets longer.
      await _withShift(tester, onward);
      final rect = tester.getRect(_event('Lunch'));
      expect(rect.top, 120);
      expect(rect.height, 120);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page.accepted, [('Lunch', (day: 1, start: 3, end: 6))]);
      expect(_node(tester, 'Lunch').hasPrimaryFocus, isTrue);
    });

    testWidgets('a mouse moves it to the day it is over (${direction.name})', (
      tester,
    ) async {
      final page = await _open(tester, _Page(direction: direction));
      final middle = tester.getCenter(_event('Lunch'));
      final pointer = await _take(tester, middle);
      await _moveTo(
        tester,
        pointer,
        middle +
            Offset(direction == TextDirection.ltr ? _dayWidth : -_dayWidth, 0),
      );
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.lunch.slot, (day: 1, start: 2, end: 4));
    });
  }

  testWidgets('Space and Space again changes nothing', (tester) async {
    final page = await _open(tester, const _Page());
    await _focus(tester, 'Lunch');
    await _key(tester, LogicalKeyboardKey.space);
    await _key(tester, LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(page.accepted, isEmpty);
    expect(_node(tester, 'Lunch').hasPrimaryFocus, isTrue);
  });

  testWidgets('the keys go out to the bin and in from the list', (
    tester,
  ) async {
    final page = await _open(tester, const _Page(turns: false));
    page.change(() => page.locked = 3);
    await _focus(tester, 'Call');
    await _key(tester, LogicalKeyboardKey.space);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(find.text('Bin <1'), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(page.binned, ['Call']);
    await _focus(tester, 'Task');
    await _key(tester, LogicalKeyboardKey.space);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(page.task.slot, (day: 0, start: 1, end: 3));
    expect(_node(tester, 'Task').hasPrimaryFocus, isTrue);
  });

  testWidgets('a screen reader moves it and its end', (tester) async {
    final handle = tester.ensureSemantics();
    final page = await _open(tester, const _Page());
    SemanticsNode node() => tester.getSemantics(
      find.descendant(of: _event('Lunch'), matching: find.byType(RawButton)),
    );
    Future<void> perform(SemanticsAction what, [Object? arguments]) async {
      semanticsOwner().performAction(node().id, what, arguments);
      await tester.pump();
      await tester.pump();
      await tester.pump();
    }

    final actions = [
      for (final id in node().getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!,
    ];
    expect([
      for (final action in actions) action.label,
    ], unorderedEquals(['Pick up', 'Move the start', 'Move the end']));
    Future<void> act(String label) => perform(
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(
        actions.firstWhere((action) => action.label == label),
      ),
    );

    await act('Pick up');
    expect(node().getSemanticsData().value, 'This week');
    expect(node().getSemanticsData().increasedValue, 'Day 0, 3 to 5');
    await perform(SemanticsAction.increase);
    expect(node().getSemanticsData().value, 'Day 0, 3 to 5');
    await perform(SemanticsAction.decrease);
    expect(node().getSemanticsData().value, 'Day 0, 2 to 4');
    await perform(SemanticsAction.dismiss);
    expect(page.accepted, isEmpty);

    await act('Move the end');
    await perform(SemanticsAction.increase);
    expect(node().getSemanticsData().value, 'Day 0, 2 to 5');
    await perform(SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(page.lunch.slot, (day: 0, start: 2, end: 5));
    handle.dispose();
  });

  testWidgets('at 200 % text it is the same', (tester) async {
    final page = await _open(tester, const _Page(textScale: 2));
    final end = tester.getCenter(_handle('Call', 'end'));
    final pointer = await _take(tester, end);
    await _moveTo(tester, pointer, end + const Offset(0, 80));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.call.slot, (day: 1, start: 2, end: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the schedule scrolls at its edge, and the place goes along', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final middle = tester.getCenter(_event('Lunch'));
    final pointer = await _take(tester, middle);
    await _moveTo(tester, pointer, Offset(middle.dx, 395));
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(page.list.offset, page.list.position.maxScrollExtent);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.lunch.slot!.end, _lines);
    expect(page.turned, isNot(contains(AxisDirection.right)));
  });

  testWidgets('the keys scroll to the place', (tester) async {
    final page = await _open(tester, const _Page());
    await _focus(tester, 'Lunch');
    await _key(tester, LogicalKeyboardKey.space);
    for (var i = 0; i < 12; i++) {
      await _key(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(page.list.offset, greaterThan(200));
    expect(tester.getRect(_event('Lunch')).bottom, lessThanOrEqualTo(400));
    await _key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });

  group('pages', () {
    const edge = Offset(150 + _days * _dayWidth - 5, 180);

    testWidgets('turn while something rests at the edge', (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(tester, tester.getCenter(_event('Lunch')));
      await _moveTo(tester, pointer, edge);
      await tester.pump(const Duration(milliseconds: 400));
      expect(page.turned, isEmpty);
      await tester.pump(const Duration(milliseconds: 200));
      expect(page.turned, [AxisDirection.right]);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(page.page, 2);
      await tester.pump(const Duration(milliseconds: 100));
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.lunch.slot!.day, 8);
      await tester.pump(const Duration(seconds: 3));
      expect(page.turned, hasLength(2));
    });

    testWidgets('stay while it moves along the edge', (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(tester, tester.getCenter(_event('Lunch')));
      await _moveTo(tester, pointer, edge);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
        await _moveBy(tester, pointer, const Offset(0, 25));
      }
      expect(page.turned, isEmpty);
      await pointer.up();
      await tester.pumpAndSettle();
    });

    testWidgets('stay for one that is taken at the edge', (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(
        tester,
        tester.getTopLeft(_event('Lunch')) + const Offset(6, 30),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(page.turned, isEmpty);
      await _moveBy(tester, pointer, const Offset(60, 0));
      await _moveBy(tester, pointer, const Offset(-60, 0));
      await tester.pump(const Duration(milliseconds: 600));
      expect(page.turned, [AxisDirection.left]);
      await pointer.up();
      await tester.pumpAndSettle();
    });

    testWidgets('turn for the keys, which go on with the event', (
      tester,
    ) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Lunch');
      await _key(tester, LogicalKeyboardKey.space);
      for (var i = 0; i < 4; i++) {
        await _key(tester, LogicalKeyboardKey.arrowRight);
      }
      expect(page.page, 1);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page.accepted, [('Lunch', (day: 4, start: 3, end: 5))]);
      expect(_node(tester, 'Lunch').hasPrimaryFocus, isTrue);
    });
  });

  testWidgets('a new event is drawn on the schedule', (tester) async {
    final page = await _open(tester, const _Page());
    final event = _Event('New', (day: 2, start: 3, end: 4));
    RawDragAreaState area() => RawDragArea.of(tester.element(find.text('Bin')));
    Drag start() => area().startDrag(
      [event],
      const Offset(500, 130),
      edge: RawDragEdge.end,
    );
    var drag = start();
    await tester.pump();
    drag.update(DragUpdateDetails(globalPosition: const Offset(500, 240)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      tester.getRect(_event('New')),
      const Rect.fromLTRB(450, 120, 600, 240),
    );
    await _key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_event('New'), findsNothing);
    drag = start();
    await tester.pump();
    drag.update(DragUpdateDetails(globalPosition: const Offset(500, 282)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    drag.end(DragEndDetails());
    await tester.pumpAndSettle();
    expect(page.accepted, [('New', (day: 2, start: 3, end: 7))]);
  });

  testWidgets('a handle takes the event that still glides home', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    page.change(() => page.locked = 2);
    final middle = tester.getCenter(_event('Lunch'));
    final pointer = await _take(tester, middle);
    await _moveTo(tester, pointer, middle + const Offset(2 * _dayWidth, 0));
    await pointer.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('carries 1'), findsOneWidget);
    final end = tester.getCenter(_handle('Lunch', 'end'));
    final next = await _take(tester, end);
    expect(find.text('carries 1'), findsNothing);
    await _moveTo(tester, next, end + const Offset(0, 40));
    await next.up();
    await tester.pumpAndSettle();
    expect(page.lunch.slot, (day: 0, start: 2, end: 5));
  });

  testWidgets('the schedule goes away with an event in hand', (tester) async {
    await _open(tester, const _Page());
    final pointer = await _take(tester, tester.getCenter(_event('Lunch')));
    await tester.pumpWidget(harness(const _Page(hasSchedule: false)));
    await tester.pump();
    await _moveBy(tester, pointer, const Offset(20, 20));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('carries 1'), findsNothing);
  });

  testWidgets('the event goes away while its end is dragged', (tester) async {
    final page = await _open(tester, const _Page());
    final end = tester.getCenter(_handle('Call', 'end'));
    final pointer = await _take(tester, end);
    page.change(() => page.events.remove(page.call));
    await tester.pump();
    await _moveBy(tester, pointer, const Offset(0, 20));
    await pointer.cancel();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_event('Call'), findsNothing);
  });

  testWidgets('one that it does not accept goes past it', (tester) async {
    final page = await _open(tester, const _Page());
    page.change(() => page.takesTasks = false);
    await tester.pump();
    final from = tester.getTopLeft(_event('Task')) + const Offset(10, 10);
    final pointer = await _take(tester, from);
    await _moveTo(tester, pointer, const Offset(310, 130));
    expect(_event('Task'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.accepted, isEmpty);
    await _focus(tester, 'Task');
    await _key(tester, LogicalKeyboardKey.space);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(find.text('Bin <1'), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });

  testWidgets('a list in the places scrolls for a pointer and the keys', (
    tester,
  ) async {
    final list = ScrollController();
    addTearDown(list.dispose);
    final shown = <int>[], accepted = <int>[];
    tester.view
      ..physicalSize = const Size(400, 400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      harness(
        RawDragArea(
          child: RawDragPlaces<String, int>(
            label: 'Hours',
            placeAt: (drag, at) => (at.dy - 50 + list.offset) ~/ 50,
            nextPlace: (drag, from, way) => switch (way) {
              AxisDirection.down => (from ?? 0) + 1,
              AxisDirection.up when from != null && from > 0 => from - 1,
              _ => null,
            },
            rectOf: (place) =>
                Rect.fromLTWH(0, 50 + place * 50 - list.offset, 400, 50),
            placeLabel: (place) => '$place',
            onReveal: (place) {
              shown.add(place);
              list.jumpTo((place * 50.0 - 200).clamp(0, 1150));
            },
            onAccept: (drag, place) => accepted.add(place),
            builder: (context, drag, place) => Column(
              children: [
                const SizedBox(height: 50, child: Text('Whole days')),
                Expanded(
                  child: ListView(
                    controller: list,
                    children: [
                      RawDraggable<String>(
                        data: 'Event',
                        label: 'Event',
                        builder: (context, states) =>
                            const SizedBox(height: 50, child: Text('Event')),
                      ),
                      const SizedBox(height: 1450),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final pointer = await _take(tester, const Offset(100, 75));
    await _moveTo(tester, pointer, const Offset(100, 390));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final down = list.offset;
    expect(down, greaterThan(100));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(accepted.single, closeTo((340 + down) / 50, 1));
    expect(shown, isEmpty);

    list.jumpTo(0);
    await tester.pump();
    Focus.of(tester.element(find.text('Event'))).requestFocus();
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.space);
    for (var i = 0; i < 10; i++) {
      await _key(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(shown, [for (var i = 1; i <= 10; i++) i]);
    expect(list.offset, 300);
    await _key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(accepted.last, 10);
  });

  testWidgets('the page is not built again while something moves', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final middle = tester.getCenter(_event('Lunch'));
    final pointer = await _take(tester, middle);
    final before = page.builds;
    // In one place.
    for (var i = 0; i < 6; i++) {
      await _moveBy(tester, pointer, const Offset(2, 1));
    }
    expect(page.builds, before);
    await pointer.up();
    await tester.pumpAndSettle();
  });
}
