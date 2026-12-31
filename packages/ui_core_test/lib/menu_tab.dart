/// Tests that Tab leaves what a design system's menus and selects open.
///
/// ```dart
/// testTabLeavesMenu(
///   app: (home) => PlannerApp(home: home),
///   menus: {
///     'a menu': () => PlannerMenu(
///       label: 'Sort',
///       items: [('Name', () {}), ('Date', () {})],
///     ),
///   },
/// );
/// ```
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that Tab closes an open menu and goes on to the control after its button, and that Shift+Tab closes it and goes
/// back to the button.
///
/// [app] puts a home page in the design system's app. [menus] are what to test, such as a menu and a select, with their
/// names. In each, the button is the first control that the keyboard reaches.
void testTabLeavesMenu({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> menus,
}) {
  for (final MapEntry(key: name, value: menu) in menus.entries) {
    testWidgets('Tab leaves $name and closes it', (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final after = FocusNode(debugLabel: 'after the menu');
      addTearDown(after.dispose);
      for (final back in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await _rest(tester);
        await tester.pumpWidget(
          app(
            Column(
              children: [
                SizedBox(
                  height: 600,
                  child: Align(alignment: Alignment.topLeft, child: menu()),
                ),
                Focus(
                  focusNode: after,
                  child: const SizedBox(width: 40, height: 40),
                ),
              ],
            ),
          ),
        );
        await _rest(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _rest(tester);
        final button = FocusManager.instance.primaryFocus!;
        final at = button.rect;
        final before = _said(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await _rest(tester);
        final open = _said(tester).difference(before);
        expect(open, isNotEmpty, reason: 'Return opened nothing.');
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await _rest(tester);
        if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await _rest(tester);
        expect(
          _said(tester).intersection(open),
          isEmpty,
          reason: 'It is still open after Tab.',
        );
        final focus = FocusManager.instance.primaryFocus;
        back
            ? expect(focus?.rect, at, reason: 'Shift+Tab: $focus')
            : expect(focus, after);
      }
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
      semantics.dispose();
    }, variant: const TargetPlatformVariant({TargetPlatform.windows}));
  }
}

// All that a screen reader finds on the screen.
Set<String> _said(WidgetTester tester) {
  final said = <String>{};
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) said.add(node.getSemanticsData().label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return said..remove('');
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
