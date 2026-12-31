/// Tests for the keyboard on a design system's slider ([testSliderKeys]) and for Escape while it is dragged
/// ([testSliderEscape]).
///
/// ```dart
/// testSliderKeys(
///   app: (home) => PlannerApp(home: home),
///   slider: (value, onChanged) => PlannerSlider(
///     value: value,
///     max: 100,
///     divisions: 20,
///     onChanged: onChanged,
///   ),
/// );
/// testSliderEscape(
///   app: (home) => PlannerApp(home: home),
///   slider: (value, onChanged, onChangeEnd) => PlannerSlider(
///     value: value,
///     max: 100,
///     onChanged: onChanged,
///     onChangeEnd: onChangeEnd,
///   ),
/// );
/// ```
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests a slider with the keyboard: an arrow key takes a step, Page Up and Page Down a larger one, and Home and End go
/// to the ends.
///
/// [app] puts a home page in the design system's app. [slider] builds a slider from 0 to 100 in steps of 5, with the
/// value and the callback for a change.
void testSliderKeys({
  required Widget Function(Widget home) app,
  required Widget Function(double value, ValueChanged<double> onChanged) slider,
}) {
  testWidgets('a slider: arrow keys, Page Up, Page Down, Home and End', (
    tester,
  ) async {
    var value = 40.0;
    await tester.pumpWidget(
      app(
        Center(
          child: SizedBox(
            width: 320,
            child: StatefulBuilder(
              builder: (context, setState) =>
                  slider(value, (to) => setState(() => value = to)),
            ),
          ),
        ),
      ),
    );
    await _rest(tester);
    Future<double> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await _rest(tester);
      return value;
    }

    // A slider may have buttons before it.
    for (var stop = 0; stop < 4 && value == 40; stop++) {
      await press(LogicalKeyboardKey.tab);
      await press(LogicalKeyboardKey.end);
    }
    expect(value, 100, reason: 'End goes to the end.');
    expect(await press(LogicalKeyboardKey.home), 0);
    expect(await press(LogicalKeyboardKey.arrowRight), 5);
    final up = await press(LogicalKeyboardKey.pageUp);
    expect(up, greaterThan(10), reason: 'Page Up takes a larger step.');
    expect(await press(LogicalKeyboardKey.pageDown), 5);
    expect(await press(LogicalKeyboardKey.pageDown), 0);
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
}

/// Tests that Escape takes back the drag of a slider: the value is again what it was when the pointer came down, the
/// slider says so once in `onChangeEnd`, and the pointer moves nothing more until it is pressed again.
///
/// [app] puts a home page in the design system's app. [slider] builds a slider from 0 to 100, with the value and the
/// callbacks for a change and for the end of a drag. For a slider with no such end, set [tellsEnd] to false.
void testSliderEscape({
  required Widget Function(Widget home) app,
  required Widget Function(
    double value,
    ValueChanged<double> onChanged,
    ValueChanged<double> onChangeEnd,
  )
  slider,
  bool tellsEnd = true,
}) {
  testWidgets('Escape takes back the drag of a slider', (tester) async {
    var value = 40.0;
    final ends = <double>[];
    final room = GlobalKey();
    await tester.pumpWidget(
      app(
        Center(
          child: SizedBox(
            key: room,
            width: 320,
            child: StatefulBuilder(
              builder: (context, setState) =>
                  slider(value, (to) => setState(() => value = to), ends.add),
            ),
          ),
        ),
      ),
    );
    await _rest(tester);
    final box = tester.getRect(find.byKey(room));
    TestGesture? drag;
    // The track is somewhere in the slider's height, beside its label.
    for (var y = box.top + 4; value == 40 && y < box.bottom; y += 6) {
      await drag?.up();
      await _rest(tester);
      ends.clear();
      drag = await tester.startGesture(Offset(box.left + 140, y));
      for (var i = 0; i < 5; i++) {
        await drag.moveBy(const Offset(20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
    }
    expect(value, greaterThan(50), reason: 'The drag moved nothing.');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _rest(tester);
    expect(value, 40, reason: 'The slider kept the value of the drag.');
    await drag!.moveBy(const Offset(40, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await drag.up();
    await _rest(tester);
    expect(value, 40, reason: 'The pointer still moved the slider.');
    if (tellsEnd) expect(ends, [40], reason: 'What onChangeEnd heard.');
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}
