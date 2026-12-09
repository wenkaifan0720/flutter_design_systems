// A calendar's days take no focus: the grid holds it and lights the
// keyboard's day. So a day says it presses, and does not say it can be
// focused: on the web the engine makes each node that says so a Tab stop of
// the browser's, and the browser's Tab (past the view's last stop, or in a
// popover that does not loop) landed on a day that nothing focused or lit.
import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

Widget _calendar(RawCalendarController c, {int months = 1}) => harness(
  Align(
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 340.0 * months,
      child: RawCalendarDatePicker(
        controller: c,
        months: months,
        dayBuilder: (context, day, states) =>
            SizedBox(height: 44, child: Center(child: Text('${day.date.day}'))),
      ),
    ),
  ),
);

RawCalendarController _controller({
  RawCalendarMode mode = RawCalendarMode.single,
}) => RawCalendarController(
  firstDate: DateTime(2025),
  lastDate: DateTime(2027, 12, 31),
  mode: mode,
  initialMonth: DateTime(2026, 1, 28),
  currentDate: DateTime(2026, 1, 15),
);

List<SemanticsData> _days(String month) => [
  for (final node
      in find.semantics.byLabel(RegExp('$month \\d+, 2026')).evaluate())
    node.getSemanticsData(),
];

void main() {
  testWidgets('a day says it presses, and not that it can be focused', (
    tester,
  ) async {
    final c = _controller();
    addTearDown(c.dispose);
    await tester.pumpWidget(_calendar(c));
    final days = _days('January');
    expect(days, hasLength(31));
    for (final day in days) {
      expect(day.hasAction(SemanticsAction.tap), isTrue, reason: day.label);
      expect(day.flagsCollection.isButton, isTrue, reason: day.label);
      expect(
        day.flagsCollection.isFocused,
        Tristate.none,
        reason: '${day.label} says it can be focused',
      );
      expect(
        day.hasAction(SemanticsAction.focus),
        isFalse,
        reason: '${day.label} offers to take the focus',
      );
    }
  });

  testWidgets('nor in a range calendar of two months', (tester) async {
    final c = _controller(mode: RawCalendarMode.range);
    addTearDown(c.dispose);
    await tester.pumpWidget(_calendar(c, months: 2));
    final days = [..._days('January'), ..._days('February')];
    expect(days, hasLength(31 + 28));
    for (final day in days) {
      expect(day.flagsCollection.isFocused, Tristate.none, reason: day.label);
      expect(day.hasAction(SemanticsAction.focus), isFalse, reason: day.label);
    }
  });

  testWidgets('the grid is the one stop, and still says so; Tab lights the '
      'keyboard\'s day and a press on a day still selects it', (tester) async {
    final c = _controller();
    addTearDown(c.dispose);
    await tester.pumpWidget(_calendar(c));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final grid = semanticsOf(
      tester,
      find.byType(RawCalendarDatePicker),
    ).getSemanticsData();
    expect(grid.flagsCollection.isFocused, Tristate.isTrue);
    expect(grid.hasAction(SemanticsAction.focus), isTrue);

    final ten = find.semantics.byLabel(RegExp('January 10, 2026')).evaluate();
    semanticsOwner().performAction(ten.single.id, SemanticsAction.tap);
    await tester.pump();
    expect(c.selectedDate, DateTime(2026, 1, 10));
  });

  testWidgets('a button elsewhere still says it can be focused', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Center(
          child: RawButton(
            onPressed: () {},
            builder: (context, states, _) => const Text('Save'),
          ),
        ),
      ),
    );
    final data = semanticsOf(tester, find.byType(RawButton)).getSemanticsData();
    expect(data.flagsCollection.isFocused, Tristate.isFalse);
    expect(data.hasAction(SemanticsAction.focus), isTrue);
  });
}
