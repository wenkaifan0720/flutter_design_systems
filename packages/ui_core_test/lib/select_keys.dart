/// A test for the keyboard and a finger in a design system's select ([testSelectKeys]).
///
/// ```dart
/// testSelectKeys(
///   app: (home) => PlannerApp(home: home),
///   select: (options, value, onChanged) =>
///       PlannerSelect(options: options, value: value, onChanged: onChanged),
/// );
/// ```
library;

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/opened.dart';

/// Tests that the arrow keys in a [select] start from its value, and that a typed letter goes to the option that starts
/// with it, whether the list was opened with a click, Enter or Space.
///
/// On the closed select it tests that Down, Up and Alt with Down open the list, and that a letter opens it at the option
/// that starts with it and chooses nothing yet. Alt with Up takes the option and closes the list.
///
/// With a finger it tests that a tap on an option takes it, and that the page under the open list hears nothing of it.
///
/// [app] puts a home page in the design system's app. [select] builds the select with the options, the value and the
/// callback for a choice.
void testSelectKeys({
  required Widget Function(Widget home) app,
  required Widget Function(
    List<String> options,
    String value,
    ValueChanged<String?> onChanged,
  )
  select,
}) {
  _testClosed(app, select);
  _testFinger(app, select);
  for (final MapEntry(key: way, value: opening) in _ways.entries) {
    for (final (value, key, press, choice) in const [
      ('Pears', LogicalKeyboardKey.arrowDown, 'Down', 'Plums'),
      ('Pears', LogicalKeyboardKey.arrowUp, 'Up', 'Apples'),
      ('Pears', LogicalKeyboardKey.keyQ, 'q', 'Quinces'),
    ]) {
      testWidgets(
        "a select's list opened with $way: $press goes from $value to $choice",
        (tester) async {
          String? chosen;
          Widget page() => app(
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: 320,
                  child: select(_options, value, (to) => chosen = to),
                ),
              ),
            ),
          );
          await opening(tester, page);
          await restOf(tester);
          expect(
            find.text(_options.last).hitTestable(),
            findsOneWidget,
            reason: 'The list is open.',
          );
          await tester.sendKeyEvent(
            key,
            character: key == LogicalKeyboardKey.keyQ ? 'q' : null,
          );
          await restOf(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await restOf(tester);
          expect(chosen, choice);
        },
        variant: const TargetPlatformVariant({TargetPlatform.macOS}),
      );
    }
  }
}

// The keys on the closed select, and the one that takes an option.
void _testClosed(
  Widget Function(Widget home) app,
  Widget Function(
    List<String> options,
    String value,
    ValueChanged<String?> onChanged,
  )
  select,
) {
  const variant = TargetPlatformVariant({TargetPlatform.macOS});
  final open = find.text(_options.last).hitTestable();
  String? chosen;

  Future<void> show(WidgetTester tester, String value) async {
    chosen = null;
    await _field(
      tester,
      () => app(
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: 320,
              child: select(_options, value, (to) => chosen = to),
            ),
          ),
        ),
      ),
    );
    expect(open, findsNothing, reason: 'The list is open already.');
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    bool alt = false,
  }) async {
    if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(key);
    if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await restOf(tester);
  }

  for (final (name, key, alt) in const [
    ('Down', LogicalKeyboardKey.arrowDown, false),
    ('Up', LogicalKeyboardKey.arrowUp, false),
    ('Alt with Down', LogicalKeyboardKey.arrowDown, true),
  ]) {
    testWidgets('$name opens a closed select at its value', (tester) async {
      await show(tester, 'Pears');
      await press(tester, key, alt: alt);
      expect(open, findsOneWidget, reason: '$name opened nothing.');
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      expect(chosen, 'Plums');
    }, variant: variant);
  }

  for (final (typed, option) in const [('q', 'Quinces'), ('pl', 'Plums')]) {
    testWidgets('$typed typed on a closed select opens it at $option', (
      tester,
    ) async {
      await show(tester, 'Apples');
      for (final letter in typed.characters.toList()) {
        await tester.sendKeyEvent(_letters[letter]!, character: letter);
      }
      await restOf(tester);
      expect(open, findsOneWidget, reason: '$typed opened nothing.');
      expect(chosen, isNull, reason: 'Nothing is chosen before Enter.');
      await press(tester, LogicalKeyboardKey.enter);
      expect(chosen, option);
    }, variant: variant);
  }

  testWidgets("Alt with Up takes the option in a select's list", (
    tester,
  ) async {
    await show(tester, 'Pears');
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowUp, alt: true);
    expect(chosen, 'Plums');
    expect(open, findsNothing, reason: 'The list is still open.');
  }, variant: variant);
}

// A list that lets a press through closes as if it was beside it, and presses what is under it.
void _testFinger(
  Widget Function(Widget home) app,
  Widget Function(
    List<String> options,
    String value,
    ValueChanged<String?> onChanged,
  )
  select,
) {
  testWidgets(
    "a finger takes an option of a select's list, and the page under it hears nothing",
    (tester) async {
      const page = Key('page');
      String? chosen;
      await tester.pumpWidget(
        app(
          Listener(
            key: page,
            behavior: HitTestBehavior.opaque,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: 320,
                  child: select(_options, 'Pears', (to) => chosen = to),
                ),
              ),
            ),
          ),
        ),
      );
      await restOf(tester);
      await tester.tap(find.text('Pears').hitTestable().first);
      await restOf(tester);
      final last = find.text(_options.last).hitTestable();
      expect(last, findsOneWidget, reason: 'The list is open.');
      final under = tester.renderObject(find.byKey(page));
      final from = tester.getCenter(find.text(_options.first).hitTestable());
      final to = tester.getCenter(last);
      for (var at = from; at.dy <= to.dy; at += const Offset(0, 4)) {
        expect(
          tester.hitTestOnBinding(at).path.map((entry) => entry.target),
          isNot(contains(under)),
          reason: 'A press at $at in the list goes through to the page.',
        );
      }
      await tester.tap(last);
      await restOf(tester);
      expect(chosen, _options.last);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}

const _letters = {
  'l': LogicalKeyboardKey.keyL,
  'p': LogicalKeyboardKey.keyP,
  'q': LogicalKeyboardKey.keyQ,
};

const _options = ['Apples', 'Pears', 'Plums', 'Quinces'];

typedef _Opening = Future<void> Function(
  WidgetTester tester,
  ValueGetter<Widget> page,
);

final Map<String, _Opening> _ways = {
  'a click': (tester, page) async {
    final at = await _field(tester, page);
    // Built anew, so that no key was pressed before the click.
    await tester.pumpWidget(const SizedBox());
    await restOf(tester);
    await tester.pumpWidget(page());
    await restOf(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: at);
    await mouse.down(at);
    await mouse.up();
    // Where a list opens over its field, the row under the pointer would have
    // the keys.
    await mouse.moveTo(const Offset(790, 590));
  },
  'Return': (tester, page) async {
    await _field(tester, page);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  },
  'Space': (tester, page) async {
    await _field(tester, page);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
  },
};

// Goes to the select with Tab, and tells where its middle is.
Future<Offset> _field(WidgetTester tester, ValueGetter<Widget> page) async {
  await tester.pumpWidget(page());
  await restOf(tester);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await restOf(tester);
  return FocusManager.instance.primaryFocus!.rect.center;
}
