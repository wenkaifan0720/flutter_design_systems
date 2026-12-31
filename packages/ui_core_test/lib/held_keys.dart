/// A test that a held key presses a design system's controls once
/// ([testHeldKeys]).
///
/// ```dart
/// testHeldKeys(
///   app: (home) => PlannerApp(home: home),
///   once: {
///     'button': (act) => PlannerButton(onPressed: act, child: const Text('Send')),
///     'switch': (act) => PlannerSwitch(value: true, onChanged: (_) => act()),
///   },
///   again: {
///     'number field': (act) => PlannerNumberField(
///       value: 2,
///       min: 1,
///       max: 9,
///       onChanged: (_) => act(),
///     ),
///   },
/// );
/// ```
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests what a design system's controls do while a key is held: the keyboard repeats it, about 30 times a second.
///
/// [app] puts a home page in the design system's app. Each control is built with a callback to call each time it acts.
///
/// [once] are the controls that Space or Enter presses, such as a button, a checkbox, a switch or a row. They act once
/// however long the key is held, so that a form isn't sent ten times. `RawButton` of ui_core does so; a control with a
/// `FocusableActionDetector` of its own takes a `RawPressAction`.
///
/// [again] are the controls that go on while a key is held, and are meant to. By name:
///
/// - a stepper, a number field, a date field's parts, a slider and a wheel, with Arrow Up. This is the default key.
/// - the plus and the minus of a stepper that are buttons, in a `RawStepButtons` of ui_core, with Space. Name the key for
///   them in [keys].
/// - a button made to repeat, such as `GlassButton(repeats: true)`, with Space too. It has a clock of its own, so it is
///   held for three seconds.
///
/// Don't change these to act once.
void testHeldKeys({
  required Widget Function(Widget home) app,
  required Map<String, Widget Function(VoidCallback act)> once,
  Map<String, Widget Function(VoidCallback act)> again = const {},
  Map<String, LogicalKeyboardKey> keys = const {},
}) {
  Future<int Function()> show(
    WidgetTester tester,
    Widget Function(VoidCallback act) control,
  ) async {
    var acted = 0;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      app(Center(child: SizedBox(width: 320, child: control(() => acted++)))),
    );
    await _rest(tester);
    return () => acted;
  }

  for (final MapEntry(key: name, value: control) in once.entries) {
    testWidgets('a held key: a $name acts once', (tester) async {
      var works = false;
      for (final key in [LogicalKeyboardKey.space, LogicalKeyboardKey.enter]) {
        final acted = await show(tester, control);
        // A control may have others before it.
        for (var stop = 0; stop < 4 && acted() == 0; stop++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await _rest(tester);
          await _hold(tester, key);
        }
        works |= acted() > 0;
        expect(
          acted(),
          lessThan(2),
          reason:
              '${key.keyLabel.trim().isEmpty ? 'Space' : key.keyLabel} is '
              'held: use a RawButton or a RawPressAction.',
        );
      }
      expect(works, isTrue, reason: 'Neither Space nor Enter presses it.');
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
  }

  for (final MapEntry(key: name, value: control) in again.entries) {
    testWidgets('a held key: a $name goes on', (tester) async {
      final acted = await show(tester, control);
      for (var stop = 0; stop < 4 && acted() == 0; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _rest(tester);
        await _hold(tester, keys[name] ?? LogicalKeyboardKey.arrowUp);
      }
      expect(acted(), greaterThan(3), reason: 'It is meant to repeat.');
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
  }
}

Future<void> _hold(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(key);
  await tester.pump(const Duration(milliseconds: 500));
  for (var i = 0; i < 75; i++) {
    await tester.sendKeyRepeatEvent(key);
    await tester.pump(const Duration(milliseconds: 33));
  }
  await tester.sendKeyUpEvent(key);
  await _rest(tester);
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
