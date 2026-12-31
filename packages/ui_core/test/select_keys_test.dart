// RawSelectKeys round a select of an app's own: what opens the list, where the
// letters go, and Alt with Up. testSelectKeys asks the same of every design
// system.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  const cities = ['Lima', 'Lisbon', 'Oslo'];
  final chosen = <String>[];
  setUp(chosen.clear);

  Future<void> show(
    WidgetTester tester, {
    bool enabled = true,
    bool typeToFind = true,
  }) async {
    await tester.pumpWidget(
      harness(
        RawPopover(
          arrowKeyNavigation: true,
          typeToFind: typeToFind,
          anchorBuilder: (context, anchor) => RawSelectKeys(
            isOpen: anchor.isOpen,
            onOpen: enabled ? anchor.open : null,
            child: RawButton(
              autofocus: true,
              onPressed: anchor.toggle,
              builder: (context, states, _) => const Text('City'),
            ),
          ),
          overlayBuilder: (context, info) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final city in cities)
                RawButton(
                  onPressed: () {
                    chosen.add(city);
                    info.close();
                  },
                  semanticLabel: city,
                  builder: (context, states, _) => Text(city),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool open() => find.text('Oslo').evaluate().isNotEmpty;

  Future<void> key(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? held,
  }) async {
    if (held != null) await tester.sendKeyDownEvent(held);
    await tester.sendKeyEvent(key);
    if (held != null) await tester.sendKeyUpEvent(held);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String letters) async {
    for (final letter in letters.characters) {
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA, character: letter);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('Down, Up and Alt with Down open the list', (tester) async {
    await show(tester);
    for (final (name, held) in [
      (LogicalKeyboardKey.arrowDown, null),
      (LogicalKeyboardKey.arrowUp, null),
      (LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.altLeft),
    ]) {
      await key(tester, name, held: held);
      expect(open(), isTrue);
      await key(tester, LogicalKeyboardKey.escape);
      expect(open(), isFalse);
    }
  });

  testWidgets('Alt with Up, a shortcut and the disabled select open nothing', (
    tester,
  ) async {
    await show(tester);
    await key(
      tester,
      LogicalKeyboardKey.arrowUp,
      held: LogicalKeyboardKey.altLeft,
    );
    await key(
      tester,
      LogicalKeyboardKey.arrowDown,
      held: LogicalKeyboardKey.controlLeft,
    );
    expect(open(), isFalse);
    await show(tester, enabled: false);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await type(tester, 'o');
    expect(open(), isFalse);
  });

  testWidgets('letters typed before the list is up all go to it', (
    tester,
  ) async {
    await show(tester);
    await type(tester, 'lis');
    expect(chosen, isEmpty);
    await key(tester, LogicalKeyboardKey.enter);
    expect(chosen, ['Lisbon']);
  });

  testWidgets('a list that knows no letters opens, and drops them', (
    tester,
  ) async {
    await show(tester, typeToFind: false);
    await type(tester, 'o');
    expect(open(), isTrue);
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    expect(chosen, ['Lima']);
  });

  testWidgets('Alt with Up takes the option that has the focus', (
    tester,
  ) async {
    await show(tester);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(
      tester,
      LogicalKeyboardKey.arrowUp,
      held: LogicalKeyboardKey.altLeft,
    );
    expect(chosen, ['Lisbon']);
    expect(open(), isFalse);
  });

  testWidgets('with no option in focus Alt with Up only closes the list', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text('City'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(open(), isTrue);
    await key(
      tester,
      LogicalKeyboardKey.arrowUp,
      held: LogicalKeyboardKey.altLeft,
    );
    expect(chosen, isEmpty);
    expect(open(), isFalse);
  });
}
