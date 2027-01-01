// Escape while a control is dragged: RawDragEscape in the sliders, the dial, the
// colour picker and the split view, and round a control of an app's own.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  final calls = <String>[];
  var passed = 0;
  setUp(() {
    calls.clear();
    passed = 0;
  });

  // [child] with something round it that takes and counts the presses of keys that go on.
  Future<void> show(WidgetTester tester, WidgetBuilder child) async {
    await tester.pumpWidget(
      harness(
        Focus(
          autofocus: true,
          onKeyEvent: (_, event) {
            if (event is! KeyUpEvent) passed++;
            return KeyEventResult.handled;
          },
          child: Center(
            child: SizedBox(width: 220, child: Builder(builder: child)),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> drag(TestGesture pointer, double by) async {
    for (var i = 0; i < 5; i++) {
      await pointer.moveBy(Offset(by / 5, 0));
    }
  }

  Future<void> showSlider(WidgetTester tester) async {
    var value = 40.0;
    await show(
      tester,
      (context) => StatefulBuilder(
        builder: (context, setState) => RawSlider(
          value: value,
          max: 100,
          thumbSize: const Size.square(20),
          onChangeStart: (v) => calls.add('start ${v.round()}'),
          onChanged: (v) {
            calls.add('${v.round()}');
            setState(() => value = v);
          },
          onChangeEnd: (v) => calls.add('end ${v.round()}'),
          trackBuilder: (context, details) => const SizedBox.expand(),
        ),
      ),
    );
  }

  testWidgets('a slider goes back to its value and ends the drag once', (
    tester,
  ) async {
    await showSlider(tester);
    final middle = tester.getCenter(find.byType(RawSlider));
    final pointer = await tester.startGesture(middle);
    await drag(pointer, 60);
    expect(calls.first, 'start 40');
    // No frame since the last move.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(calls.sublist(calls.length - 2), ['40', 'end 40']);
    final told = calls.length;
    await drag(pointer, 60);
    await pointer.up();
    await tester.pump();
    expect(calls, hasLength(told));
    expect(passed, 0);

    // The next drag is as usual, and Escape after it goes on.
    calls.clear();
    final again = await tester.startGesture(middle);
    await drag(again, 60);
    await again.up();
    await tester.pump();
    expect(calls.first, 'start 40');
    expect(calls.last, 'end 80');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(passed, 1);
  });

  testWidgets('held longer, Escape goes no further', (tester) async {
    await showSlider(tester);
    final pointer = await tester.startGesture(
      tester.getCenter(find.byType(RawSlider)),
    );
    await drag(pointer, 60);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await pointer.up();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    expect(passed, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(passed, 1);
  });

  testWidgets('another key while it is dragged goes on', (tester) async {
    await showSlider(tester);
    final pointer = await tester.startGesture(
      tester.getCenter(find.byType(RawSlider)),
    );
    await drag(pointer, 60);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    expect(passed, 1);
    await pointer.up();
    expect(calls.last, 'end 80');
  });

  testWidgets('a range slider goes back to both its values', (tester) async {
    var values = const RawRangeValues(20, 60);
    final ends = <RawRangeValues>[];
    await show(
      tester,
      (context) => StatefulBuilder(
        builder: (context, setState) => RawRangeSlider(
          values: values,
          max: 100,
          thumbSize: const Size.square(20),
          onChanged: (v) => setState(() => values = v),
          onChangeEnd: ends.add,
          trackBuilder: (context, details) => const SizedBox.expand(),
          thumbBuilder: (context, index, states) => const SizedBox.expand(),
        ),
      ),
    );
    final at = tester.getRect(find.byType(RawRangeSlider));
    final pointer = await tester.startGesture(
      at.topLeft + const Offset(130, 10),
    );
    await drag(pointer, 60);
    expect(values.end, greaterThan(70));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await drag(pointer, -100);
    await pointer.up();
    await tester.pump();
    expect(values, const RawRangeValues(20, 60));
    expect(ends, [const RawRangeValues(20, 60)]);
  });

  testWidgets('a dial goes back to its value and ends the drag once', (
    tester,
  ) async {
    var value = 40.0;
    await show(
      tester,
      (context) => StatefulBuilder(
        builder: (context, setState) => RawDialPicker(
          value: value,
          max: 100,
          onChangeStart: (v) => calls.add('start ${v.round()}'),
          onChanged: (v) {
            calls.add('${v.round()}');
            setState(() => value = v);
          },
          onChangeEnd: (v) => calls.add('end ${v.round()}'),
          builder: (context, details) => const SizedBox.square(dimension: 200),
        ),
      ),
    );
    // From the arc's left end over its top.
    final pointer = await tester.startGesture(
      tester.getCenter(find.byType(RawDialPicker)) - const Offset(80, 0),
    );
    for (var i = 0; i < 5; i++) {
      await pointer.moveBy(const Offset(16, -16));
    }
    expect(calls.first, 'start 40');
    expect(value, isNot(40));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(value, 40);
    expect(calls.sublist(calls.length - 2), ['40', 'end 40']);
    final told = calls.length;
    await pointer.moveBy(const Offset(60, 60));
    await pointer.up();
    await tester.pump();
    expect(calls, hasLength(told));
    expect(passed, 0);
  });

  testWidgets('a colour goes back in the area and on the hue slider', (
    tester,
  ) async {
    const before = HSVColor.fromAHSV(1, 200, .5, .5);
    final colour = RawColorController()..value = before;
    addTearDown(colour.dispose);
    await show(
      tester,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 100,
            child: RawColorArea(
              controller: colour,
              builder: (context, details) => const SizedBox.expand(),
              thumbBuilder: (context, details) =>
                  const SizedBox.square(dimension: 16),
            ),
          ),
          RawColorSlider(
            controller: colour,
            channel: RawColorChannel.hue,
            trackBuilder: (context, channel, color) =>
                const SizedBox(height: 8),
            thumbBuilder: (context, states) =>
                const SizedBox.square(dimension: 16),
          ),
        ],
      ),
    );
    for (final part in [RawColorArea, RawColorSlider]) {
      final pointer = await tester.startGesture(
        tester.getCenter(find.byType(part)),
      );
      await drag(pointer, 60);
      expect(colour.value, isNot(before), reason: '$part');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await drag(pointer, -60);
      await pointer.up();
      await tester.pump();
      expect(colour.value, before, reason: '$part');
    }
    expect(passed, 0);
  });

  testWidgets('the divider of a split view goes back', (tester) async {
    final shares = <double>[];
    await show(
      tester,
      (context) => SizedBox(
        height: 100,
        child: RawSplitView(
          onChanged: shares.add,
          dividerBuilder: (context, states, axis) => const SizedBox.expand(),
          first: const SizedBox.expand(),
          second: const SizedBox.expand(),
        ),
      ),
    );
    final pointer = await tester.startGesture(
      tester.getCenter(find.byType(RawSplitView)),
      kind: PointerDeviceKind.mouse,
    );
    await drag(pointer, 60);
    expect(shares.last, greaterThan(.7));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(shares.last, .5);
    final told = shares.length;
    await drag(pointer, 60);
    await pointer.up();
    await tester.pump();
    expect(shares, hasLength(told));
    expect(passed, 0);
  });

  testWidgets('a control turned off hears nothing', (tester) async {
    await show(
      tester,
      (context) => const RawDragEscape<int>(
        value: 3,
        onEscape: null,
        child: SizedBox(height: 40),
      ),
    );
    final pointer = await tester.startGesture(
      tester.getCenter(find.byType(RawDragEscape<int>)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(passed, 1);
    await pointer.up();
  });

  testWidgets('a control taken away while it is dragged leaves nothing', (
    tester,
  ) async {
    await showSlider(tester);
    final pointer = await tester.startGesture(
      tester.getCenter(find.byType(RawSlider)),
    );
    await drag(pointer, 60);
    calls.clear();
    await show(tester, (context) => const SizedBox());
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(passed, 1);
    expect(calls, isEmpty);
    await pointer.up();
  });
}
