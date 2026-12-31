/// A test for what a screen reader in a browser hears of a menu ([testMenuRoles]).
///
/// ```dart
/// testMenuRoles(
///   app: (home) => PlannerApp(home: home),
///   menus: {
///     'a select': (
///       () => PlannerSelect(
///         options: const ['Hall', 'Garden'],
///         value: 'Hall',
///         onChanged: (_) {},
///       ),
///       const ['Hall', 'Garden'],
///     ),
///   },
/// );
/// ```
library;

import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'src/internal/opened.dart';

/// Tests that a screen reader in a browser finds a menu in each of [menus] once it is open, and its rows as the items of
/// the menu, not as buttons beside each other. The test needs no browser.
///
/// The names in [actions] are menus whose rows only do something. Such a row isn't one of several to choose, on or off.
///
/// [app] puts a home page in the design system's app. [menus] are what to test, such as a menu, a select and a menu bar,
/// each with the names of its rows. They are tested in a desktop's window, but the names in [onPhones] on a phone too:
/// many a menu is a sheet of buttons there.
void testMenuRoles({
  required Widget Function(Widget home) app,
  required Map<String, (ValueGetter<Widget>, List<String>)> menus,
  Set<String> actions = const {},
  Set<String> onPhones = const {},
}) {
  for (final MapEntry(key: name, value: (menu, rows)) in menus.entries) {
    for (final (where, platform, window) in [
      ('in a window', TargetPlatform.macOS, const Size(1200, 900)),
      ('on a phone', TargetPlatform.iOS, const Size(400, 820)),
    ]) {
      if (platform == TargetPlatform.iOS && !onPhones.contains(name)) continue;
      testWidgets('$name is a menu in a browser, $where', (tester) async {
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        debugRawWebSemanticsOverride = true;
        try {
          Future<void> show() async {
            await tester.pumpWidget(const SizedBox());
            await restOf(tester);
            await tester.pumpWidget(app(Center(child: menu())));
            await restOf(tester);
          }

          await show();
          var found = <_Row>[];
          final controls = [for (final rect in controlsOn(tester)) rect.center];
          for (final at in controls) {
            if (at != controls.first) await show();
            await tester.tapAt(at);
            await restOf(tester);
            found = _rowsOn(tester);
            if (rows.every((row) => found.any((node) => node.isNamed(row)))) {
              break;
            }
          }
          expect(
            [
              for (final row in rows)
                if (!found.any((node) => node.isNamed(row))) row,
            ],
            isEmpty,
            reason: 'No press opens a menu with these rows.',
          );
          expect(
            [
              for (final row in rows)
                for (final node in found)
                  if (node.isNamed(row) && !node.isItem)
                    '$row: ${node.role.name}',
            ],
            isEmpty,
            reason: 'These rows are no items of a menu.',
          );
          expect(
            [
              for (final node in found)
                if (node.isInMenu && !node.isItem)
                  '${node.label}: ${node.role.name}',
            ],
            isEmpty,
            reason: 'A menu has something to press that is no item of it.',
          );
          if (actions.contains(name)) {
            expect(
              [
                for (final row in rows)
                  for (final node in found)
                    if (node.isNamed(row) &&
                        node.role != SemanticsRole.menuItem)
                      '$row: ${node.role.name}',
              ],
              isEmpty,
              reason: 'These rows sound like a choice.',
            );
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpWidget(const SizedBox());
          await restOf(tester);
        } finally {
          debugRawWebSemanticsOverride = null;
          semantics.dispose();
        }
      }, variant: TargetPlatformVariant({platform}));
    }
  }
}

// Something to press, and whether it is in a menu.
class _Row {
  _Row(this.label, this.role, {required this.isInMenu});

  final String label;

  final SemanticsRole role;

  final bool isInMenu;

  bool isNamed(String name) => label.split('\n').any((line) => line == name);

  bool get isItem => switch (role) {
    SemanticsRole.menuItem ||
    SemanticsRole.menuItemCheckbox ||
    SemanticsRole.menuItemRadio => true,
    _ => false,
  };
}

List<_Row> _rowsOn(WidgetTester tester) {
  final rows = <_Row>[];
  void visit(SemanticsNode node, {required bool isInMenu}) {
    var inside = isInMenu;
    if (!node.isMergedIntoParent) {
      final data = node.getSemanticsData();
      if (data.role == SemanticsRole.menu) inside = true;
      final hidden = data.flagsCollection.isHidden;
      final disabled = data.flagsCollection.isEnabled == Tristate.isFalse;
      if (!hidden && (disabled || data.hasAction(SemanticsAction.tap))) {
        rows.add(_Row(data.label, data.role, isInMenu: isInMenu));
      }
    }
    node.visitChildren((child) {
      visit(child, isInMenu: inside);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root, isInMenu: false);
  }
  return rows;
}
