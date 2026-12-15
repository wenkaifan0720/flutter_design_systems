// The keyboard's day and a header's arrow: one part reads focused at a time,
// as in Material's CalendarDatePicker, whose focused day is its grid's
// (`_dayGridFocus.hasFocus ? _focusedDay : null`) and whose header arrows
// stand outside that grid.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  testWidgets('the keyboard\'s day is lit while the grid holds the focus, '
      'not while a header\'s arrow does; the grid\'s keys there move no day', (
    tester,
  ) async {
    final c = RawCalendarController(
      firstDate: DateTime(2025),
      lastDate: DateTime(2027, 12, 31),
      initialMonth: DateTime(2026, 1, 28),
      currentDate: DateTime(2026, 1, 15),
    );
    addTearDown(c.dispose);
    final grid = FocusNode(debugLabel: 'grid');
    final previous = FocusNode(debugLabel: 'previous');
    addTearDown(grid.dispose);
    addTearDown(previous.dispose);
    final lit = <DateTime>{};
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 340,
            child: RawCalendarDatePicker(
              controller: c,
              focusNode: grid,
              dayBuilder: (context, day, states) {
                if (day.inMonth) {
                  states.contains(WidgetState.focused)
                      ? lit.add(day.date)
                      : lit.remove(day.date);
                }
                return SizedBox(
                  height: 44,
                  child: Center(child: Text(day.label)),
                );
              },
              headerBuilder: (context, header) => Row(
                children: [
                  Expanded(child: Text(header.label)),
                  RawButton(
                    focusNode: previous,
                    onPressed: header.previous,
                    semanticLabel: 'Previous month',
                    builder: (context, states, _) => const Text('<'),
                  ),
                  RawButton(
                    onPressed: header.next,
                    semanticLabel: 'Next month',
                    builder: (context, states, _) => const Text('>'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Tab to the grid: its day lights.
    for (var i = 0; i < 4 && !grid.hasPrimaryFocus; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(grid.hasPrimaryFocus, isTrue);
    expect(lit, {DateTime(2026, 1, 28)});

    // Tab on to the header's arrow: the arrow holds the focus, so the day
    // goes out.
    for (var i = 0; i < 4 && !previous.hasPrimaryFocus; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(previous.hasPrimaryFocus, isTrue);
    expect(grid.hasFocus, isTrue, reason: 'the arrow stands inside the grid');
    expect(lit, isEmpty, reason: 'two parts would read focused');

    // The grid's keys are not the arrow's: no day moves out of sight, and
    // no day is told to a screen reader.
    tester.takeAnnouncements();
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(previous.hasPrimaryFocus, isTrue);
    expect(c.focusedDay, DateTime(2026, 1, 28));
    expect(c.month, DateTime(2026));
    expect(tester.takeAnnouncements(), isEmpty);

    // Enter on the arrow still turns the month, the keyboard's day with it.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(c.month, DateTime(2025, 12));
    expect(lit, isEmpty);

    // Back on the grid the day lights again, and the keys are its own.
    grid.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(c.focusedDay, DateTime(2025, 12, 29));
    expect(lit, {DateTime(2025, 12, 29)});
  });

  testWidgets('Tab reaches the month\'s arrows, then its days, as in '
      'Material\'s date picker; Shift+Tab goes back', (tester) async {
    final c = RawCalendarController(
      firstDate: DateTime(2025),
      lastDate: DateTime(2027, 12, 31),
      initialMonth: DateTime(2026, 1, 28),
    );
    addTearDown(c.dispose);
    final grid = FocusNode(debugLabel: 'grid');
    final previous = FocusNode(debugLabel: 'previous');
    final next = FocusNode(debugLabel: 'next');
    final before = FocusNode(debugLabel: 'before');
    for (final node in [grid, previous, next, before]) {
      addTearDown(node.dispose);
    }
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RawButton(
                  focusNode: before,
                  onPressed: () {},
                  semanticLabel: 'Before',
                  builder: (context, states, _) => const Text('Before'),
                ),
                RawCalendarDatePicker(
                  controller: c,
                  focusNode: grid,
                  dayBuilder: (context, day, states) => SizedBox(
                    height: 44,
                    child: Center(child: Text(day.label)),
                  ),
                  headerBuilder: (context, header) => Row(
                    children: [
                      Expanded(child: Text(header.label)),
                      RawButton(
                        focusNode: previous,
                        onPressed: header.previous,
                        semanticLabel: 'Previous month',
                        builder: (context, states, _) => const Text('<'),
                      ),
                      RawButton(
                        focusNode: next,
                        onPressed: header.next,
                        semanticLabel: 'Next month',
                        builder: (context, states, _) => const Text('>'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    before.requestFocus();
    await tester.pump();
    final order = <FocusNode>[];
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      order.add(FocusManager.instance.primaryFocus!);
    }
    expect(order, [previous, next, grid]);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pump();
    expect(next.hasPrimaryFocus, isTrue);
  });
}
