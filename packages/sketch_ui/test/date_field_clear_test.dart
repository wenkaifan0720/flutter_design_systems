// A date the app lets go back to none: with onCleared, while the field
// holds a day its calendar has a Clear key under it, at its end; pressing
// it closes the calendar and the field shows its hint again. A field with
// no onCleared, or no day, shows no Clear key. The range field the same.
// SketchDatePicker had no way back to no day: its onChanged never gave
// null, so an optional "date started" needed a key of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);
final _today = DateTime(2026, 11, 19);

Finder get _clear => find.widgetWithText(SketchButton, 'Clear');

// The Clear key stands under the calendar, its end at the calendar's end.
void _underTheCalendar(WidgetTester tester) {
  final calendar = tester.getRect(find.byType(SketchCalendar));
  final key = tester.getRect(_clear);
  final rtl = Directionality.of(tester.element(_clear)) == TextDirection.rtl;
  expect(key.top, greaterThanOrEqualTo(calendar.bottom));
  expect(
    rtl ? key.left : key.right,
    moreOrLessEquals(rtl ? calendar.left : calendar.right, epsilon: 0.5),
  );
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('${direction.name}: Clear under the calendar empties a date '
        'field', (tester) async {
      DateTime? day = DateTime(2026, 11, 23);
      await pumpSketch(
        tester,
        StatefulBuilder(
          builder: (context, set) => SketchDatePicker(
            labelText: 'Started on',
            hintText: 'Not started',
            value: day,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (d) => set(() => day = d),
            onCleared: () => set(() => day = null),
          ),
        ),
        direction: direction,
      );
      expect(find.text('Nov 23, 2026'), findsOneWidget);
      await tester.tap(find.byIcon(LucideIcons.calendar));
      await tester.pumpAndSettle();
      expect(_clear, findsOneWidget);
      _underTheCalendar(tester);

      await tester.tap(_clear);
      await tester.pumpAndSettle();
      expect(day, isNull);
      expect(find.byType(SketchCalendar), findsNothing);
      expect(find.text('Not started'), findsOneWidget);

      // With no day there is nothing to clear.
      await tester.tap(find.byIcon(LucideIcons.calendar));
      await tester.pumpAndSettle();
      expect(find.byType(SketchCalendar), findsOneWidget);
      expect(_clear, findsNothing);
      // A day chosen again shows it once more.
      await tester.tap(find.text('24'));
      await tester.pumpAndSettle();
      expect(day, DateTime(2026, 11, 24));
    });
  }

  testWidgets('a date field with no onCleared keeps its day: no Clear key', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      SketchDatePicker(
        labelText: 'Due',
        value: DateTime(2026, 11, 23),
        firstDate: _first,
        lastDate: _last,
        currentDate: _today,
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.byIcon(LucideIcons.calendar));
    await tester.pumpAndSettle();
    expect(find.byType(SketchCalendar), findsOneWidget);
    expect(_clear, findsNothing);
  });

  testWidgets('Clear under the range calendar empties a range field', (
    tester,
  ) async {
    SketchDateRange? away = SketchDateRange(
      start: DateTime(2026, 11, 20),
      end: DateTime(2026, 11, 23),
    );
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchDateRangePicker(
          labelText: 'Away',
          hintText: 'Choose the days',
          value: away,
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          onChanged: (r) => set(() => away = r),
          onCleared: () => set(() => away = null),
        ),
      ),
    );
    await tester.tap(find.byIcon(LucideIcons.calendarRange));
    await tester.pumpAndSettle();
    _underTheCalendar(tester);
    await tester.tap(_clear);
    await tester.pumpAndSettle();
    expect(away, isNull);
    expect(find.byType(SketchCalendar), findsNothing);
    expect(find.text('Choose the days'), findsOneWidget);
  });
}
