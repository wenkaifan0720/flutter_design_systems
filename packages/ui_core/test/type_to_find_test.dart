// A typed letter goes to a row: in a list of the app's own, in a popover with
// arrow keys, and nowhere else.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Align(alignment: Alignment.topLeft, child: home),
);

Widget _row(String text, {String? label, bool enabled = true}) => RawButton(
  key: ValueKey(text),
  onPressed: enabled ? () {} : null,
  semanticLabel: label,
  builder: (context, states, _) =>
      SizedBox(height: 40, width: 200, child: Text(text)),
);

// The text of the row that has the focus.
String? _focused() {
  String? text;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
    if (e.widget case RawButton(key: ValueKey<String>(:final value))) {
      text = value;
    }
    return text == null;
  });
  return text;
}

Future<void> _type(WidgetTester tester, String letters) async {
  for (final letter in letters.split('')) {
    await tester.sendKeyEvent(
      LogicalKeyboardKey(letter.codeUnitAt(0)),
      character: letter,
    );
  }
  await tester.pumpAndSettle();
}

Future<void> _pause(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 1));

void main() {
  const cities = ['Lima', 'Oslo', 'Lisbon', 'Paris'];

  testWidgets('a letter goes to the next row, and round', (tester) async {
    await tester.pumpWidget(
      _app(
        RawTypeToFind(
          child: Column(children: [for (final city in cities) _row(city)]),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_focused(), 'Lima');
    await _type(tester, 'l');
    expect(_focused(), 'Lisbon');
    await _type(tester, 'l');
    expect(_focused(), 'Lima');
    await _pause(tester);
    await _type(tester, 'lis');
    expect(_focused(), 'Lisbon');
    await _type(tester, 'p');
    expect(_focused(), 'Paris', reason: 'It spells nothing: a new start.');
    await _pause(tester);
    await _type(tester, 'x');
    expect(_focused(), 'Paris', reason: 'No row starts with it.');
    await _pause(tester);
  });

  testWidgets('a row is found by its label, and only if it is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        RawTypeToFind(
          child: Column(
            children: [
              _row('Lima'),
              _row('Oslo', enabled: false),
              _row('✓', label: 'Quito'),
              _row('Osaka'),
            ],
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await _type(tester, 'q');
    expect(_focused(), '✓');
    await _type(tester, 'o');
    expect(_focused(), 'Osaka');
    await _pause(tester);
  });

  testWidgets('the letters of a text field stay in it', (tester) async {
    final text = TextEditingController();
    final node = FocusNode();
    addTearDown(text.dispose);
    addTearDown(node.dispose);
    await tester.pumpWidget(
      _app(
        RawTypeToFind(
          child: Column(
            children: [
              SizedBox(
                width: 200,
                child: EditableText(
                  controller: text,
                  focusNode: node,
                  style: const TextStyle(fontSize: 14),
                  cursorColor: const Color(0xFF101010),
                  backgroundCursorColor: const Color(0xFF101010),
                ),
              ),
              _row('Lima'),
            ],
          ),
        ),
      ),
    );
    node.requestFocus();
    await tester.pump();
    await _type(tester, 'l');
    expect(node.hasPrimaryFocus, isTrue);
  });

  for (final (arrows, find, name) in const [
    (true, true, 'Oslo'),
    (true, false, 'Lima'),
    (false, true, 'Lima'),
  ]) {
    testWidgets(
      'a popover with arrowKeyNavigation: $arrows, typeToFind: $find: '
      'the letter o ends on $name',
      (tester) async {
        await tester.pumpWidget(
          _app(
            RawPopover(
              arrowKeyNavigation: arrows,
              typeToFind: find,
              anchorBuilder: (context, anchor) => RawButton(
                onPressed: anchor.toggle,
                builder: (context, _, _) => const Text('Cities'),
              ),
              overlayBuilder: (context, _) =>
                  Column(children: [for (final city in cities) _row(city)]),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(_focused(), 'Lima');
        await _type(tester, 'o');
        expect(_focused(), name);
        await _pause(tester);
      },
    );
  }

  testWidgets('a popover opened with a click: the first letter goes to a row', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        RawPopover(
          arrowKeyNavigation: true,
          anchorBuilder: (context, anchor) => RawButton(
            onPressed: anchor.toggle,
            builder: (context, _, _) => const Text('Cities'),
          ),
          overlayBuilder: (context, _) =>
              Column(children: [for (final city in cities) _row(city)]),
        ),
      ),
    );
    await tester.tap(find.text('Cities'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_focused(), isNull);
    await _type(tester, 'l');
    expect(_focused(), 'Lima');
    await _pause(tester);
  });

  // AppKit's list goes on to the next such row after a pause, and stays where it
  // is while the same letter is typed quickly (macOS 27.3); its menu stays on the
  // first (macOS 26).
  for (final (platform, inMenu, paused, quick) in const [
    (TargetPlatform.macOS, false, [1, 2, 3, 1], [1, 1, 1]),
    (TargetPlatform.macOS, true, [1, 1, 1, 1], [1, 1, 1]),
    (TargetPlatform.windows, false, [1, 2, 3, 1], [1, 2, 3]),
    (TargetPlatform.windows, true, [1, 2, 3, 1], [1, 2, 3]),
  ]) {
    testWidgets(
      'the same letter again in a ${inMenu ? 'menu' : 'list'}, ${platform.name}',
      (tester) async {
        final rows = [
              'Apples',
              'Bananas',
              'Berries',
              'Blueberries',
              'Cherries',
            ],
            letters = RawTypedLetters(inMenu: inMenu);
        addTearDown(letters.dispose);
        var at = 0;
        int type(String letter) => at = letters.next(letter, rows, at) ?? at;
        expect([
          for (final _ in paused)
            await () async {
              final to = type('b');
              await _pause(tester);
              return to;
            }(),
        ], paused);
        at = 0;
        expect([for (final _ in quick) type('b')], quick);
        await _pause(tester);
        // More letters spell a row, and one that goes on with nothing starts anew.
        expect([type('b'), type('l')], [anything, 3]);
        expect(type('c'), 4);
        await _pause(tester);
      },
      variant: TargetPlatformVariant.only(platform),
    );
  }

  testWidgets(
    "on a Mac a popover's letters are a menu's, and those of a list aren't",
    (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RawPopover(
                arrowKeyNavigation: true,
                anchorBuilder: (context, anchor) => RawButton(
                  onPressed: anchor.toggle,
                  builder: (context, _, _) => const Text('Cities'),
                ),
                overlayBuilder: (context, _) =>
                    Column(children: [for (final city in cities) _row(city)]),
              ),
              RawTypeToFind(
                child: Column(
                  children: [for (final city in cities) _row('$city too')],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await _type(tester, 'l');
        expect(_focused(), 'Lima');
        await _pause(tester);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (final city in ['Lisbon', 'Lima']) {
        await _type(tester, 'l');
        expect(_focused(), '$city too');
        await _pause(tester);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
