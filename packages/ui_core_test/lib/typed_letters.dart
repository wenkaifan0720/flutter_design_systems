/// Tests for typing in a design system's menu ([testTypedLetters]) and tree ([testTreeLetters]).
///
/// ```dart
/// testTypedLetters(
///   app: (home) => PlannerApp(home: home),
///   menu: (items, onChosen) => PlannerMenu(
///     label: 'Sort',
///     items: [for (final item in items) (item, () => onChosen(item))],
///   ),
/// );
/// ```
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/opened.dart';

/// Tests that a typed letter goes to the item that starts with it, in a menu opened with the keyboard.
///
/// The same letter again goes on to the next such item, and on a Mac it stays on the first, as in the menus of macOS.
///
/// [app] puts a home page in the design system's app. [menu] builds the button with its menu, or a menu that is always
/// there, with the items and the callback for a choice.
void testTypedLetters({
  required Widget Function(Widget home) app,
  required Widget Function(List<String> items, ValueChanged<String> onChosen)
  menu,
}) {
  for (final (typed, choice, platform) in const [
    ('s', 'Size', TargetPlatform.macOS),
    ('dd', 'Date', TargetPlatform.macOS),
    ('dd', 'Day', TargetPlatform.windows),
    ('day', 'Day', TargetPlatform.macOS),
    ('xs', 'Size', TargetPlatform.macOS),
  ]) {
    testWidgets('a menu opened with Return: typing "$typed" goes to $choice', (
      tester,
    ) async {
      String? chosen;
      await tester.pumpWidget(
        app(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: menu(_items, (item) => chosen = item),
            ),
          ),
        ),
      );
      await restOf(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await restOf(tester);
      if (find.text(_items.last).hitTestable().evaluate().isEmpty) {
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await restOf(tester);
      }
      expect(
        find.text(_items.last).hitTestable(),
        findsOneWidget,
        reason: 'The menu is open.',
      );
      for (final letter in typed.split('')) {
        await tester.sendKeyEvent(
          LogicalKeyboardKey(letter.codeUnitAt(0)),
          character: letter,
        );
        await tester.pump();
      }
      await restOf(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await restOf(tester);
      expect(chosen, choice);
    }, variant: TargetPlatformVariant.only(platform));
  }
}

/// Tests that a typed letter goes to the row of a tree that starts with it, and that it opens and selects nothing.
///
/// [app] puts a home page in the design system's app. [tree] builds a tree with one folder, open or closed, and the folders in it.
void testTreeLetters({
  required Widget Function(Widget home) app,
  required Widget Function(String folder, List<String> inside) tree,
}) {
  testWidgets(
    'a typed letter goes to the row of the tree that starts with it',
    (tester) async {
      await tester.pumpWidget(
        app(
          Align(
            alignment: Alignment.topLeft,
            child: tree('Files', const ['Notes', 'Maps']),
          ),
        ),
      );
      await restOf(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await restOf(tester);
      if (find.text('Maps').evaluate().isEmpty) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await restOf(tester);
      }
      for (final (letter, row) in const [
        ('m', 'Maps'),
        ('f', 'Files'),
        ('n', 'Notes'),
      ]) {
        await tester.sendKeyEvent(
          LogicalKeyboardKey(letter.codeUnitAt(0)),
          character: letter,
        );
        await restOf(tester);
        expect(
          FocusManager.instance.primaryFocus?.rect.contains(
            tester.getCenter(find.text(row)),
          ),
          isTrue,
          reason: '"$letter" goes to $row.',
        );
      }
      expect(find.text('Maps'), findsOneWidget);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}

const _items = ['Name', 'Date', 'Size', 'Day'];
