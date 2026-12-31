/// A test for what a screen reader hears of a design system's progress bars ([testProgressBars]).
///
/// ```dart
/// testProgressBars(
///   app: (home) => PlannerApp(home: home),
///   bars: {
///     'a bar': (value, label) => PlannerProgressBar(value: value, label: label),
///   },
/// );
/// ```
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, debugRawWebSemanticsOverride;

/// Tests that a screen reader hears the name of a progress bar and how far the work is, and that in a browser it is a
/// progress bar there too. A button or a row with a bar in it stays what it is.
///
/// [app] puts a home page in the design system's app. [bars] are what to test, such as a bar and a ring, with their
/// names. Each is built with a value from 0 to 1 and a label.
void testProgressBars({
  required Widget Function(Widget home) app,
  required Map<String, Widget Function(double value, String label)> bars,
}) {
  for (final MapEntry(key: name, value: bar) in bars.entries) {
    testWidgets('$name is a progress bar for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(() => debugRawWebSemanticsOverride = null);
      for (final inBrowser in [false, true]) {
        debugRawWebSemanticsOverride = inBrowser;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          app(Center(child: SizedBox(width: 240, child: bar(0.4, 'Upload')))),
        );
        await tester.pump(const Duration(seconds: 1));
        final heard = <SemanticsData>[];
        void visit(SemanticsNode node) {
          final data = node.getSemanticsData();
          if (data.label.contains('Upload')) heard.add(data);
          // Its data has theirs.
          if (node.mergeAllDescendantsIntoThisNode) return;
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        visit(tester.semantics.find(find.byType(Center).first));
        final where = inBrowser ? 'in a browser' : 'outside a browser';
        expect(heard, hasLength(1), reason: 'its name is read once $where');
        expect(heard.single.value, contains('40'), reason: where);
        if (!inBrowser) continue;
        expect(heard.single.role, SemanticsRole.progressBar);
        expect(heard.single.minValue, '0');
        expect(heard.single.maxValue, '100');
      }
      semantics.dispose();
    });

    testWidgets('a button with $name in it is a button for a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      addTearDown(() => debugRawWebSemanticsOverride = null);
      final inside = SizedBox(width: 240, child: bar(0.4, 'Upload'));
      for (final (where, whole) in [
        ('a button', RawButton(onPressed: () {}, builder: (_, _, _) => inside)),
        (
          'a row',
          MergeSemantics(
            child: Semantics(button: true, onTap: () {}, child: inside),
          ),
        ),
      ]) {
        for (final inBrowser in [false, true]) {
          debugRawWebSemanticsOverride = inBrowser;
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(app(Center(child: whole)));
          await tester.pump(const Duration(seconds: 1));
          final reason =
              '$where, ${inBrowser ? 'in a browser' : 'outside a browser'}';
          final pressed = <SemanticsData>[];
          void visit(SemanticsNode node) {
            final data = node.getSemanticsData();
            if (data.hasAction(SemanticsAction.tap)) pressed.add(data);
            if (node.mergeAllDescendantsIntoThisNode) return;
            node.visitChildren((child) {
              visit(child);
              return true;
            });
          }

          visit(tester.semantics.find(find.byType(Center).first));
          expect(pressed, hasLength(1), reason: reason);
          expect(pressed.single.role, SemanticsRole.none, reason: reason);
          expect(
            pressed.single.flagsCollection.isButton,
            isTrue,
            reason: reason,
          );
          expect(pressed.single.label, contains('Upload'), reason: reason);
          expect(pressed.single.value, contains('40'), reason: reason);
        }
      }
      semantics.dispose();
    });
  }
}
