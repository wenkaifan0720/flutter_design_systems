/// A test that a screen reader on a Mac hears what each widget shows, such as the "70%" of a meter ([testValuesHeard]).
///
/// ```dart
/// testValuesHeard(
///   app: (home) => PlannerApp(home: home),
///   widgets: {
///     'a meter': () => const PlannerMeter(value: 0.7),
///   },
/// );
/// ```
library;

import 'dart:ui' show CheckedState;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import 'src/internal/opened.dart';

/// Tests that the value of each of [widgets] is heard on a Mac, and that a check box which is mixed says so.
///
/// Flutter passes on the value of a button, a slider and a text field there. That of anything else with a name, such as a
/// chart or a step of a task, is left out. ui_core's `RawValueSemantics` in the place of a `Semantics` has it in the name.
/// A box that is mixed is heard as one that isn't checked. `RawButton` has `RawWidgetsLocalizations.mixedLabel` in its name.
///
/// [app] puts a home page in the design system's app.
void testValuesHeard({
  required Widget Function(Widget home) app,
  required Map<String, Widget Function()> widgets,
}) {
  for (final MapEntry(key: name, value: build) in widgets.entries) {
    testWidgets('on a Mac a screen reader hears the value of $name', (
      tester,
    ) async {
      await tester.pumpWidget(app(Center(child: build())));
      await restOf(tester);
      expect(lostValues(tester), isEmpty, reason: 'Use RawValueSemantics.');
      await tester.pumpWidget(const SizedBox());
      await restOf(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}

/// What is on the screen and has a value that a screen reader on a Mac doesn't hear, each by its name and its value.
///
/// To be asked in a test for macOS: elsewhere a value is heard, and ui_core's widgets have one.
List<String> lostValues(WidgetTester tester) {
  final lost = <String>[];
  final mixed = RawWidgetsLocalizations.of(tester.allElements.last).mixedLabel;
  void look(SemanticsNode node) {
    var isLast = true;
    if (!node.mergeAllDescendantsIntoThisNode) {
      node.visitChildren((child) {
        isLast = false;
        look(child);
        return true;
      });
    }
    if (!isLast) return;
    final data = node.getSemanticsData();
    final flags = data.flagsCollection;
    final isKnown =
        flags.isButton ||
        flags.isSlider ||
        flags.isTextField && !flags.isReadOnly ||
        flags.isHeader ||
        flags.isImage ||
        flags.isLink;
    final name = data.label.replaceAll('\n', ', ');
    if (!isKnown && data.label.isNotEmpty && data.value.isNotEmpty) {
      lost.add('"$name": "${data.value}"');
    }
    if (flags.isChecked == CheckedState.mixed && !name.contains(mixed)) {
      lost.add('"$name": "$mixed"');
    }
  }

  for (final view in tester.binding.renderViews) {
    if (view.owner?.semanticsOwner?.rootSemanticsNode case final root?) {
      look(root);
    }
  }
  return lost;
}
