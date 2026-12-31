import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

const _a = ValueKey('a');
const _b = ValueKey('b');
Set<WidgetState> _divider = {};

// The bare reference painter: two grey panes and a dark line.
Widget _split({
  Axis axis = Axis.horizontal,
  TextDirection direction = TextDirection.ltr,
  ValueChanged<double>? onChanged,
}) => harness(
  _view(axis: axis, onChanged: onChanged),
  textDirection: direction,
);

Widget _view({Axis axis = Axis.horizontal, ValueChanged<double>? onChanged}) =>
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 401,
        height: 401,
        child: RawSplitView(
          axis: axis,
          minFirst: 100,
          minSecond: 50,
          step: 0.1,
          onChanged: onChanged,
          first: const ColoredBox(key: _a, color: Color(0xFFEEEEEE)),
          second: const ColoredBox(key: _b, color: Color(0xFFDDDDDD)),
          dividerBuilder: (context, states, axis) {
            _divider = states;
            return const ColoredBox(color: Color(0xFF000000));
          },
        ),
      ),
    );

WidgetTester tester(ContractProbe p) => p.tester;

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  behaviourContract(
    'RawSplitView',
    build: (c) => _view(),
    node: () => find.bySemanticsLabel('Resize'),
    semantics: isSemantics(
      label: 'Resize',
      isSlider: true,
      isFocusable: true,
      hasEnabledState: true,
      isEnabled: true,
      hasIncreaseAction: true,
      hasDecreaseAction: true,
    ),
    noDisabledState:
        'a divider always resizes; a split that may not is two panes',
    keyboard: (p) async {
      await p.tabInto();
      final before = p.data.value;
      await p.key(LogicalKeyboardKey.arrowRight);
      expect(tester(p).getSize(find.byKey(_a)).width, greaterThan(200));
      expect(p.data.value, isNot(before), reason: 'the reader hears it');
      await p.key(LogicalKeyboardKey.home);
      expect(tester(p).getSize(find.byKey(_a)).width, closeTo(100, 0.01));
      await p.key(LogicalKeyboardKey.end);
      expect(tester(p).getSize(find.byKey(_b)).width, closeTo(50, 0.01));
      await p.key(LogicalKeyboardKey.enter);
      expect(tester(p).getSize(find.byKey(_a)).width, closeTo(100, 0.01));
      await p.key(LogicalKeyboardKey.enter);
      expect(tester(p).getSize(find.byKey(_b)).width, closeTo(50, 0.01));
    },
    rtl: (p) async {
      await p.tabInto();
      await p.key(LogicalKeyboardKey.arrowLeft);
      expect(
        tester(p).getSize(find.byKey(_a)).width,
        greaterThan(200),
        reason: 'the first pane is on the right: left grows it',
      );
    },
    motion: (p) async {
      await p.tabInto();
      await p.key(LogicalKeyboardKey.arrowRight);
    },
  );

  testWidgets('a drag on the divider resizes, within each pane\'s least '
      'size', (tester) async {
    await tester.pumpWidget(_split());
    expect(tester.getSize(find.byKey(_a)).width, 200);
    expect(tester.getRect(find.byKey(_b)).left, 201);
    final gesture = await tester.startGesture(const Offset(200.5, 200));
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(50, 0));
    await tester.pump();
    expect(_divider, containsAll([WidgetState.pressed, WidgetState.dragged]));
    await gesture.moveBy(const Offset(400, 0));
    await gesture.up();
    await tester.pump();
    expect(tester.getSize(find.byKey(_b)).width, 50, reason: 'its least');
    expect(_divider, isNot(contains(WidgetState.pressed)));
    expect(_divider, isNot(contains(WidgetState.dragged)));
  });

  testWidgets('the divider is a tab stop: arrows move it, Enter collapses '
      'the first pane to its least and brings it back', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final seen = <double>[];
    await tester.pumpWidget(_split(axis: Axis.vertical, onChanged: seen.add));
    await _press(tester, LogicalKeyboardKey.tab);
    expect(_divider, contains(WidgetState.focused));
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(tester.getSize(find.byKey(_a)).height, closeTo(240, 0.01));
    await _press(tester, LogicalKeyboardKey.enter);
    expect(tester.getSize(find.byKey(_a)).height, closeTo(100, 0.01));
    await _press(tester, LogicalKeyboardKey.enter);
    expect(tester.getSize(find.byKey(_a)).height, closeTo(240, 0.01));
    expect(seen, hasLength(3));
  });

  testWidgets('right to left: the first pane is on the right and a drag '
      'left grows it; a screen reader hears a slider', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_split(direction: TextDirection.rtl));
    expect(tester.getRect(find.byKey(_a)).right, 401);
    final gesture = await tester.startGesture(const Offset(200.5, 200));
    await gesture.moveBy(const Offset(-30, 0));
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.up();
    await tester.pump();
    expect(tester.getSize(find.byKey(_a)).width, greaterThan(200));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Resize')),
      isSemantics(isSlider: true, hasIncreaseAction: true),
    );
    semantics.dispose();
  });

  group('a double click on the divider', () {
    double width(WidgetTester tester) => tester.getSize(find.byKey(_a)).width;

    Future<void> drag(WidgetTester tester, double by) async {
      await tester.dragFrom(
        tester.getCenter(find.bySemanticsLabel('Resize')),
        Offset(by, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(seconds: 1));
    }

    var clock = Duration.zero;

    Future<void> clicks(
      WidgetTester tester, {
      PointerDeviceKind kind = PointerDeviceKind.mouse,
      int count = 2,
      Duration between = const Duration(milliseconds: 100),
    }) async {
      final at = tester.getCenter(find.bySemanticsLabel('Resize'));
      for (var i = 0; i < count; i++) {
        final pointer = await tester.createGesture(kind: kind);
        clock += between;
        await pointer.down(at, timeStamp: clock);
        await pointer.up(timeStamp: clock + const Duration(milliseconds: 40));
        await tester.pump();
      }
      clock += const Duration(seconds: 2);
    }

    testWidgets('puts it back where it was at first', (tester) async {
      final seen = <double>[];
      await tester.pumpWidget(_split(onChanged: seen.add));
      await drag(tester, 90);
      final dragged = width(tester);
      expect(dragged, greaterThan(250));
      await clicks(tester, count: 1);
      expect(width(tester), dragged, reason: 'one click');
      await tester.pump(const Duration(seconds: 1));
      await clicks(tester, between: const Duration(milliseconds: 600));
      expect(width(tester), dragged, reason: 'two slow ones');
      await tester.pump(const Duration(seconds: 1));
      await clicks(tester);
      expect(width(tester), 200);
      expect(seen.last, 0.5);
      final told = seen.length;
      await tester.pump(const Duration(seconds: 1));
      await clicks(tester);
      expect(seen, hasLength(told), reason: 'it is there already');
    });

    testWidgets('does so after Enter too, which then closes it again', (
      tester,
    ) async {
      await tester.pumpWidget(_split());
      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(width(tester), 100);
      await clicks(tester);
      expect(width(tester), 200);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(width(tester), 100);
    });

    testWidgets('goes back to the share that the app gave at first', (
      tester,
    ) async {
      var share = 0.4;
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, setState) => Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 401,
                height: 401,
                child: RawSplitView(
                  fraction: share,
                  onChanged: (to) => setState(() => share = to),
                  first: const ColoredBox(key: _a, color: Color(0xFFEEEEEE)),
                  second: const ColoredBox(key: _b, color: Color(0xFFDDDDDD)),
                  dividerBuilder: (context, states, axis) =>
                      const ColoredBox(color: Color(0xFF000000)),
                ),
              ),
            ),
          ),
        ),
      );
      await drag(tester, 90);
      expect(share, greaterThan(0.5));
      await clicks(tester);
      expect(share, 0.4);
    });

    testWidgets('is none by a finger, or by two short drags', (tester) async {
      await tester.pumpWidget(_split());
      await drag(tester, 90);
      final dragged = width(tester);
      await clicks(tester, kind: PointerDeviceKind.touch);
      expect(width(tester), dragged);
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 2; i++) {
        await tester.dragFrom(
          tester.getCenter(find.bySemanticsLabel('Resize')),
          const Offset(6, 0),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(width(tester), greaterThan(dragged));
    });
  });

  testWidgets('a mouse drag holds the resize cursor wherever a quick hand '
      'takes the pointer, until it lets go', (tester) async {
    await tester.pumpWidget(_split());
    final at = tester.getCenter(find.bySemanticsLabel('Resize'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: at);
    addTearDown(mouse.removePointer);
    await tester.pump();
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    expect(cursor(), SystemMouseCursors.resizeLeftRight);
    await mouse.down(at);
    await tester.pump();
    await mouse.moveBy(const Offset(4, 0));
    await tester.pump();
    // 30 px a move, past the divider before a frame brings it: a read
    // before each frame and after it.
    final read = <MouseCursor?>[cursor()];
    for (var i = 0; i < 4; i++) {
      await mouse.moveBy(const Offset(30, 0));
      read.add(cursor());
      await tester.pump(const Duration(milliseconds: 16));
      read.add(cursor());
    }
    expect(read, everyElement(SystemMouseCursors.resizeLeftRight));
    await mouse.up();
    await tester.pump();
    await mouse.moveTo(tester.getCenter(find.byKey(_b)));
    await tester.pump();
    expect(cursor(), SystemMouseCursors.basic, reason: 'over a pane, at rest');
  });
}
