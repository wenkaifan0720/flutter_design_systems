// ui_core 1.0.0 (core_r7 entry 9): an empty picker marks no day chosen;
// today is only today. minimal_ui 0.10.0 drew today as chosen because its
// picker passed today as the panel's value, not because of ui_core.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  testWidgets('an empty picker marks no day chosen, today is only today', (
    tester,
  ) async {
    final controller = RawCalendarController(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027, 12, 31),
      currentDate: DateTime(2026, 11, 20),
    );
    addTearDown(controller.dispose);
    final seen = <DateTime, (RawCalendarDayDetails, Set<WidgetState>)>{};
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 340,
          child: RawCalendarDatePicker(
            controller: controller,
            dayBuilder: (context, day, states) {
              if (day.inMonth) seen[day.date] = (day, states);
              return Text(day.label);
            },
          ),
        ),
      ),
    );
    final (today, states) = seen[DateTime(2026, 11, 20)]!;
    expect(today.isToday, isTrue);
    expect(today.selected, isFalse);
    expect(states, isNot(contains(WidgetState.selected)));
    expect([
      for (final (day, states) in seen.values)
        if (day.selected || states.contains(WidgetState.selected)) day.date,
    ], isEmpty);
  });
}
