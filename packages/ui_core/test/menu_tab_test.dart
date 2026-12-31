// Tab closes an open menu and goes on from the button that opened it.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _button(String label, [VoidCallback? onPressed]) => RawButton(
  onPressed: onPressed ?? () {},
  builder: (context, _, _) =>
      SizedBox(width: 160, height: 44, child: Text(label)),
);

Widget _surface(List<Widget> children) => ColoredBox(
  color: const Color(0xFFEEEEEE),
  child: Column(mainAxisSize: MainAxisSize.min, children: children),
);

Widget _menu({
  bool? tabCloses,
  bool Function(RawOpenChangeRequest request)? asked,
  List<Widget> inside = const [],
}) => RawPopover(
  arrowKeyNavigation: true,
  tabCloses: tabCloses,
  onOpenChangeRequested: asked,
  anchorBuilder: (context, anchor) => _button('More', anchor.toggle),
  overlayBuilder: (context, info) =>
      _surface([_button('Copy'), _button('Paste'), ...inside]),
);

Widget _page(Widget part) => harness(
  Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [_button('Before'), part, _button('After')],
  ),
);

bool _isOn(WidgetTester tester, String label) =>
    Focus.of(tester.element(find.text(label))).hasPrimaryFocus;

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await _press(tester, LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}

Future<void> _openByKeys(WidgetTester tester) async {
  await _press(tester, LogicalKeyboardKey.tab);
  await _press(tester, LogicalKeyboardKey.tab);
  await _press(tester, LogicalKeyboardKey.enter);
  expect(_isOn(tester, 'Copy'), isTrue);
}

void main() {
  testWidgets('a menu that a key opened: Tab goes on past its button, '
      'Shift+Tab to the button', (tester) async {
    await tester.pumpWidget(_page(_menu()));
    await _openByKeys(tester);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    await _press(tester, LogicalKeyboardKey.tab);
    expect(find.text('Copy'), findsNothing);
    expect(_isOn(tester, 'After'), isTrue);
    await _shiftTab(tester);
    await _press(tester, LogicalKeyboardKey.enter);
    await _shiftTab(tester);
    expect(find.text('Copy'), findsNothing);
    expect(_isOn(tester, 'More'), isTrue);
  });

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a menu that ${kind.name} opened does the same', (
      tester,
    ) async {
      await tester.pumpWidget(_page(_menu()));
      for (final (back, to) in [(false, 'After'), (true, 'More')]) {
        await tester.tap(find.text('More'), kind: kind);
        await tester.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget);
        back
            ? await _shiftTab(tester)
            : await _press(tester, LogicalKeyboardKey.tab);
        expect(find.text('Copy'), findsNothing);
        expect(_isOn(tester, to), isTrue, reason: to);
      }
    });
  }

  testWidgets('Tab in a submenu closes the menus it was opened from', (
    tester,
  ) async {
    await tester.pumpWidget(
      _page(
        RawMenuBar(
          menus: [
            RawMenuEntry(
              label: 'File',
              children: [
                RawMenuEntry(label: 'New', onPressed: () {}),
                RawMenuEntry(
                  label: 'Recent',
                  children: [RawMenuEntry(label: 'a.txt', onPressed: () {})],
                ),
              ],
            ),
            const RawMenuEntry(label: 'Edit', children: []),
          ],
          itemBuilder: (context, entry, level, states) =>
              SizedBox(width: 90, height: 44, child: Text(entry.label)),
          surfaceBuilder: (context, info, items) => _surface(items),
        ),
      ),
    );
    await _press(tester, LogicalKeyboardKey.tab);
    await _press(tester, LogicalKeyboardKey.tab);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(_isOn(tester, 'a.txt'), isTrue);
    await _press(tester, LogicalKeyboardKey.tab);
    expect(find.text('a.txt'), findsNothing);
    expect(find.text('New'), findsNothing);
    expect(_isOn(tester, 'After'), isTrue);
  });

  testWidgets('a select closes too, and nothing is chosen', (tester) async {
    String? chosen;
    await tester.pumpWidget(
      _page(
        RawSelect<String>(
          options: const ['Hall', 'Garden'],
          value: 'Hall',
          onChanged: (value) => chosen = value,
          fieldBuilder: (context, field) => RawButton(
            focusNode: field.focusNode,
            onPressed: field.toggle,
            builder: (context, _, _) =>
                const SizedBox(width: 160, height: 44, child: Text('Place')),
          ),
          optionBuilder: (context, option, _) =>
              SizedBox(width: 160, height: 44, child: Text(option)),
        ),
      ),
    );
    await _press(tester, LogicalKeyboardKey.tab);
    await _press(tester, LogicalKeyboardKey.tab);
    await _press(tester, LogicalKeyboardKey.enter);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(find.text('Garden'), findsOneWidget);
    await _press(tester, LogicalKeyboardKey.tab);
    expect(find.text('Garden'), findsNothing);
    expect(chosen, isNull);
    expect(_isOn(tester, 'After'), isTrue);
  });

  testWidgets('with tabCloses: false Tab goes through the items', (
    tester,
  ) async {
    await tester.pumpWidget(_page(_menu(tabCloses: false)));
    await _openByKeys(tester);
    await _press(tester, LogicalKeyboardKey.tab);
    expect(_isOn(tester, 'Paste'), isTrue);
    await _press(tester, LogicalKeyboardKey.tab);
    expect(_isOn(tester, 'Copy'), isTrue);
  });

  testWidgets('a menu the app keeps open keeps the focus', (tester) async {
    final asked = <RawOpenChangeReason>[];
    await tester.pumpWidget(
      _page(
        _menu(
          asked: (request) {
            asked.add(request.reason);
            return request.open;
          },
        ),
      ),
    );
    await _openByKeys(tester);
    await _press(tester, LogicalKeyboardKey.tab);
    expect(asked, [
      RawOpenChangeReason.anchor,
      RawOpenChangeReason.outsidePress,
    ]);
    expect(_isOn(tester, 'Copy'), isTrue);
  });

  testWidgets('Tab goes round in a popover that is no menu, also in one opened '
      'from a menu', (tester) async {
    await tester.pumpWidget(
      _page(
        _menu(
          inside: [
            RawPopover(
              anchorBuilder: (context, anchor) =>
                  _button('Colour', anchor.toggle),
              overlayBuilder: (context, info) =>
                  _surface([_button('Red'), _button('Blue')]),
            ),
          ],
        ),
      ),
    );
    await _openByKeys(tester);
    await _press(tester, LogicalKeyboardKey.end);
    await _press(tester, LogicalKeyboardKey.enter);
    expect(_isOn(tester, 'Red'), isTrue);
    for (final to in ['Blue', 'Red']) {
      await _press(tester, LogicalKeyboardKey.tab);
      expect(_isOn(tester, to), isTrue, reason: to);
    }
    expect(find.text('Copy'), findsOneWidget);
  });
}
