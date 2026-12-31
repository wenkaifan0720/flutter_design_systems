/// A test for the keyboard on a design system's slider ([testSliderKeys]).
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

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}
