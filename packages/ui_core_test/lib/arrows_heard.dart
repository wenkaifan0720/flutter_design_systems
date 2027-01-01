/// A test that a screen reader hears the row that the arrow keys mark ([testArrowsHeard]).
///
/// ```dart
/// testArrowsHeard(
///   app: (home) => PlannerApp(home: home),
///   lists: {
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

import 'src/internal/opened.dart';

/// Tests that a screen reader hears each row of [lists] that the arrow keys go to: the focus is on it, or it is announced
/// while the focus stays in a text field. A row that is only painted as marked says nothing.
///
/// [app] puts a home page in the design system's app. Each of [lists] is a menu, a select or a list under a field, with
/// the names of its rows. The first control in it opens the list. [typed] has, by the name of a list, what is then typed:
/// the row that Enter would take has to be heard as it is typed, too.
void testArrowsHeard({
  required Widget Function(Widget home) app,
  required Map<String, (ValueGetter<Widget>, List<String>)> lists,
  Map<String, String> typed = const {},
}) {
  assert(
    typed.keys.every(lists.containsKey),
    'typed names a list not in lists.',
  );
  for (final MapEntry(key: name, value: (list, rows)) in lists.entries) {
    testWidgets('a screen reader hears the arrow keys in $name', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1200, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final semantics = tester.ensureSemantics();
      final announced = hear(tester);
      await tester.pumpWidget(app(Center(child: list())));
      await restOf(tester);

      // The rows that the last key or letter said.
      Set<String> heard() {
        final said = {
          for (final words in announced)
            for (final row in rows)
              if (words == row || words.endsWith('. $row')) row,
          ..._focusedRows(tester, rows),
        };
        announced.clear();
        return said;
      }

      final letters = typed[name];
      if (letters == null || find.byType(EditableText).evaluate().isEmpty) {
        await openByKey(tester);
      }
      if (letters != null) {
        await tester.tapAt(fieldOn(tester));
        await restOf(tester);
        announced.clear();
        await tester.enterText(find.byType(EditableText).first, letters);
        await restOf(tester);
      }
      final seen = heard();
      if (letters != null) {
        expect(
          seen,
          isNotEmpty,
          reason: 'Nobody hears which row Enter takes after "$letters".',
        );
      }
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await restOf(tester);
        final now = heard();
        expect(
          now,
          hasLength(1),
          reason: 'What is heard after arrow down ${i + 1}.',
        );
        seen.addAll(now);
      }
      expect(
        seen.length,
        greaterThan(1),
        reason: 'The arrow down goes on, and the same row is heard.',
      );
      await tester.pumpWidget(const SizedBox());
      await restOf(tester);
      semantics.dispose();
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
  }
}

// Those of [rows] with the focus.
Set<String> _focusedRows(WidgetTester tester, List<String> rows) {
  final focused = <String>{};
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.flagsCollection.isFocused == Tristate.isTrue &&
        !data.flagsCollection.isTextField) {
      final lines = data.label.split('\n');
      focused.addAll(rows.where(lines.contains));
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return focused;
}
