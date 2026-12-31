/// Escape closes what a button opened, whether a finger, a mouse or a key
/// opened it, and the button has the focus then: Enter opens it again.
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palette_fixtures.dart';
import 'support/plain_page.dart';

final ExpressiveThemeData _theme = testTheme('bloom', Brightness.light);

/// A page with [child] at its bottom end, under a field that can have the
/// focus.
Widget _page(Widget child, {FocusNode? field}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  builder: (context, app) =>
      ExpressiveHost(theme: _theme, brightness: Brightness.light, child: app!),
  home: Column(
    children: [
      SizedBox(width: 300, child: ExpressiveTextField(focusNode: field)),
      Expanded(
        child: Align(alignment: AlignmentDirectional.bottomEnd, child: child),
      ),
    ],
  ),
);

Widget _fabMenu({bool overlay = false, bool scrim = false}) =>
    ExpressiveFabMenu(
      icon: const Icon(ExpressiveSymbols.add),
      semanticLabel: 'Open',
      overlayItems: overlay,
      scrim: scrim,
      items: [
        for (final words in ['First', 'Second'])
          ExpressiveFabMenuItem(
            icon: const Icon(ExpressiveSymbols.edit),
            label: Text(words),
            onPressed: (_) {},
          ),
      ],
    );

List<ExpressiveMenuEntry> get _rows => [
  for (final words in ['First', 'Second'])
    ExpressiveMenuItem(Text(words), onPressed: () {}),
];

Widget _button(VoidCallback open) =>
    ExpressiveFilledButton(onPressed: open, child: const Text('Open'));

final Map<String, Widget Function()> _parts = {
  'a FAB menu': _fabMenu,
  'a FAB menu over the page': () => _fabMenu(overlay: true),
  'a FAB menu that dims the page': () => _fabMenu(overlay: true, scrim: true),
  'a menu': () => ExpressiveMenu(
    entries: _rows,
    builder: (context, menu) => _button(menu.toggle),
  ),
  'a menu that leaves the focus': () => ExpressiveMenu(
    entries: _rows,
    modal: false,
    builder: (context, menu) => _button(menu.toggle),
  ),
  'a menu from showExpressiveMenu': () => Builder(
    builder: (context) =>
        _button(() => showExpressiveMenu(context, entries: _rows)),
  ),
  'a popover': () => ExpressivePopover(
    content: (context) => const Text('First'),
    builder: (context, popover) => _button(popover.toggle),
  ),
};

Finder get _opener => find.bySemanticsLabel('Open');
Finder get _open => find.text('First').hitTestable();

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: name, value: part) in _parts.entries) {
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      for (final typing in [false, true]) {
        testWidgets('Escape closes $name opened by ${kind.name}'
            '${typing ? ' with the focus in a field' : ''}', (tester) async {
          final field = FocusNode();
          addTearDown(field.dispose);
          await tester.pumpWidget(_page(part(), field: field));
          if (typing) {
            field.requestFocus();
            await tester.pumpAndSettle();
          }
          expect(_open, findsNothing);
          await tester.tap(_opener, kind: kind);
          await tester.pumpAndSettle();
          expect(_open, findsOneWidget);
          await _key(tester, LogicalKeyboardKey.escape);
          expect(_open, findsNothing);
          await _key(tester, LogicalKeyboardKey.enter);
          expect(_open, findsOneWidget, reason: 'the button had the focus');
          await _key(tester, LogicalKeyboardKey.escape);
          expect(_open, findsNothing);
        });
      }
    }

    testWidgets('Escape closes $name opened by a key', (tester) async {
      await tester.pumpWidget(_page(part()));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_open, findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(_open, findsNothing);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_open, findsOneWidget, reason: 'the button had the focus');
      await _key(tester, LogicalKeyboardKey.escape);
    });
  }

  testWidgets("Escape closes a combobox's list that its arrow opened, and the "
      'field has the focus', (tester) async {
    final field = FocusNode();
    addTearDown(field.dispose);
    await tester.pumpWidget(
      _page(
        SizedBox(
          width: 300,
          child: ExpressiveCombobox<String>(
            focusNode: field,
            labelText: 'City',
            options: const [ExpressiveSelectOption('f', 'First')],
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Show suggestions'));
    await tester.pumpAndSettle();
    expect(_open, findsOneWidget);
    expect(field.hasFocus, isFalse, reason: 'the arrow brings no keyboard');
    await _key(tester, LogicalKeyboardKey.escape);
    expect(_open, findsNothing);
    expect(field.hasPrimaryFocus, isTrue);
  });

  testWidgets('Escape closes a dialog over an open FAB menu first', (
    tester,
  ) async {
    await tester.pumpWidget(_page(_fabMenu()));
    await tester.tap(_opener);
    await tester.pumpAndSettle();
    unawaited(
      showExpressiveDialog<void>(
        context: tester.element(find.text('First')),
        builder: (context) => const ExpressiveDialog(title: Text('Asked')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Asked'), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Asked'), findsNothing);
    expect(_open, findsOneWidget);
    await _key(tester, LogicalKeyboardKey.escape);
    expect(_open, findsNothing);
  });

  testWidgets('with two open FAB menus, Escape closes the last opened first', (
    tester,
  ) async {
    final closed = <String>[];
    await tester.pumpWidget(
      _page(
        Row(
          children: [
            for (final name in ['Left', 'Right'])
              ExpressiveFabMenu(
                icon: const Icon(ExpressiveSymbols.add),
                semanticLabel: name,
                onExpandedChanged: (open) {
                  if (!open) closed.add(name);
                },
                items: [
                  ExpressiveFabMenuItem(
                    icon: const Icon(ExpressiveSymbols.edit),
                    label: Text('In $name'),
                    onPressed: (_) {},
                  ),
                ],
              ),
          ],
        ),
      ),
    );
    for (final name in ['Right', 'Left']) {
      await tester.tap(find.bySemanticsLabel(name));
      await tester.pumpAndSettle();
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _key(tester, LogicalKeyboardKey.escape);
    expect(closed, ['Left']);
  });
}
