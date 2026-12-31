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

/// Tests what controls do while a key is held, which the keyboard repeats about 30 times a second. [app] puts a home page
/// in the design system's app. A control calls what it is given each time it acts.
///
/// Those in [once] are pressed with Space or Enter, such as a button or a switch. They act once, so that a form isn't sent
/// ten times. A control with a `FocusableActionDetector` of its own takes ui_core's `RawPressAction` for that.
///
/// Those in [again] go on while a key is held: Arrow Up, as for a stepper, a slider or a wheel, or the key in [keys], such
/// as Space for a plus button in a `RawStepButtons`. A button that repeats by a timer of its own is held for three seconds.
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
