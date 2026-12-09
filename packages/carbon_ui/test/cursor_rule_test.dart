// Every part a pointer drags follows the range slider's cursor rule: the
// click cursor over a track, a grab over a thumb or a grip, grabbing for the
// whole drag, the basic arrow when it is off. Each case reads the cursor the
// mouse tracker shows.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

MouseCursor? _shown() =>
    RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

Future<TestGesture> _mouseAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: at);
  addTearDown(mouse.removePointer);
  await tester.pump();
  return mouse;
}

void main() {
  testWidgets('a slider: click on the track, grab on the thumb, grabbing '
      'while dragged, not-allowed when off', (tester) async {
    var value = 0.5;
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => SizedBox(
          width: 300,
          // The bare track (no range words, no input), the thumb at its
          // middle.
          child: CarbonSlider(
            value: value,
            semanticLabel: 'Goal',
            showRange: false,
            showInput: false,
            onChanged: (v) => set(() => value = v),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(CarbonSlider));
    final mouse = await _mouseAt(tester, box.centerLeft + const Offset(24, 0));
    expect(_shown(), SystemMouseCursors.click);
    await mouse.moveTo(box.center);
    await tester.pump();
    expect(_shown(), SystemMouseCursors.grab);
    await mouse.down(box.center);
    await mouse.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(_shown(), SystemMouseCursors.grabbing);
    // Still grabbing over the track, away from the thumb.
    await mouse.moveTo(box.centerRight - const Offset(20, 0));
    await tester.pump();
    expect(_shown(), SystemMouseCursors.grabbing);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_shown(), isNot(SystemMouseCursors.grabbing));

    await pumpCarbon(
      tester,
      const SizedBox(
        width: 300,
        child: CarbonSlider(
          value: 0.5,
          semanticLabel: 'Off',
          showRange: false,
          showInput: false,
          onChanged: null,
        ),
      ),
    );
    await mouse.moveTo(tester.getRect(find.byType(CarbonSlider)).center);
    await tester.pump();
    // Carbon's own: `.cds--slider--disabled` is `cursor: not-allowed`.
    expect(_shown(), SystemMouseCursors.forbidden);
  });

  testWidgets('a range slider keeps the rule as Carbon draws it', (
    tester,
  ) async {
    var values = const CarbonRangeValues(0.2, 0.8);
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => SizedBox(
          width: 300,
          child: CarbonRangeSlider(
            values: values,
            onChanged: (v) => set(() => values = v),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(CarbonRangeSlider));
    final mouse = await _mouseAt(tester, box.center);
    expect(_shown(), SystemMouseCursors.click);
    await mouse.down(box.center);
    await mouse.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(_shown(), SystemMouseCursors.grabbing);
    await mouse.up();
    await tester.pumpAndSettle();

    await pumpCarbon(
      tester,
      const SizedBox(
        width: 300,
        child: CarbonRangeSlider(
          values: CarbonRangeValues(0.2, 0.8),
          onChanged: null,
        ),
      ),
    );
    await mouse.moveTo(tester.getRect(find.byType(CarbonRangeSlider)).center);
    await tester.pump();
    expect(_shown(), SystemMouseCursors.basic);
  });

  testWidgets('a reorder grip grabs, and the lifted row is grabbing for the '
      'whole drag', (tester) async {
    var items = const ['Woolf', 'Rilke', 'Morrison'];
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => CarbonReorderableList<String>(
          items: items,
          shrinkWrap: true,
          onReorder: (from, to) => set(() {
            final next = [...items];
            next.insert(to, next.removeAt(from));
            items = next;
          }),
          labelOf: (s) => s,
          itemBuilder: (context, s) => Text(s),
        ),
      ),
    );
    final grip = tester.getCenter(
      find.byKey(const ValueKey('Woolf')).evaluate().isEmpty
          ? find.text('Woolf')
          : find.byKey(const ValueKey('Woolf')),
    );
    final gripAt = Offset(
      tester.getRect(find.byType(CarbonReorderableList<String>)).left + 24,
      grip.dy,
    );
    final mouse = await _mouseAt(tester, gripAt);
    expect(_shown(), SystemMouseCursors.grab);
    await mouse.down(gripAt);
    await tester.pump();
    expect(_shown(), SystemMouseCursors.grabbing);
    for (var i = 0; i < 6; i++) {
      await mouse.moveBy(const Offset(0, 12));
      await tester.pump(const Duration(milliseconds: 16));
      expect(_shown(), SystemMouseCursors.grabbing);
    }
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_shown(), isNot(SystemMouseCursors.grabbing));
  });

  testWidgets('a wheel grabs and is grabbing while it turns; off, basic', (
    tester,
  ) async {
    var rows = const [9];
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => CarbonWheelPicker(
          columns: [
            CarbonWheelColumn(
              itemCount: 24,
              itemLabel: (i) => '$i',
              semanticLabel: 'Hour',
            ),
          ],
          selection: rows,
          onChanged: (v) => set(() => rows = v),
        ),
      ),
    );
    final box = tester.getRect(find.byType(CarbonWheelPicker));
    final mouse = await _mouseAt(tester, box.center);
    expect(_shown(), SystemMouseCursors.grab);
    await mouse.down(box.center);
    await mouse.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(_shown(), SystemMouseCursors.grabbing);
    await mouse.up();
    await tester.pumpAndSettle();

    await pumpCarbon(
      tester,
      CarbonWheelPicker(
        columns: [
          CarbonWheelColumn(
            itemCount: 24,
            itemLabel: (i) => '$i',
            semanticLabel: 'Hour',
          ),
        ],
        selection: const [9],
        onChanged: null,
      ),
    );
    await mouse.moveTo(tester.getRect(find.byType(CarbonWheelPicker)).center);
    await tester.pump();
    expect(_shown(), SystemMouseCursors.basic);
  });
}
