import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

// The state audit: in the open date picker a Tab reached "Sunday, November
// 1, 2026" and nothing showed. The days are reached by the arrow keys from
// the grid's one stop, never by Tab, yet each said it could be focused, and
// on the web the browser makes a Tab stop of a node that says so. A day now
// says no focus of its own.
void main() {
  testWidgets('a day of the open date picker says it is a button, and no '
      'focus of its own', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MinimalApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: SizedBox(
            width: 320,
            child: MinimalDatePicker(
              labelText: 'Due date',
              mode: MinimalDatePickerMode.date,
              value: DateTime(2026, 11, 12),
              currentDate: DateTime(2026, 11, 12),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(MinimalDatePicker));
    await tester.pumpAndSettle();

    final days = find.bySemanticsLabel(RegExp(r'November \d+, 2026'));
    expect(days, findsAtLeastNWidgets(28));
    for (final element in days.evaluate()) {
      final day = tester
          .getSemantics(find.byElementPredicate((e) => e == element))
          .getSemanticsData();
      expect(day.hasAction(SemanticsAction.tap), isTrue, reason: day.label);
      expect(day.flagsCollection.isButton, isTrue, reason: day.label);
      expect(day.flagsCollection.isFocused, Tristate.none, reason: day.label);
      expect(day.hasAction(SemanticsAction.focus), isFalse, reason: day.label);
    }
    handle.dispose();
  });
}
