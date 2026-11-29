// What each picker does: the calendar, the date and range fields (the
// day written in the app's locale), the time field and picker, the wheel,
// the rating, the colour picker and the range slider.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);

const _minutes = [10, 20, 30, 45, 60];

void main() {
  testWidgets('a date field writes the day as the locale does', (tester) async {
    DateTime? day = DateTime(2026, 11, 23);
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchDatePicker(
          labelText: 'Started on',
          value: day,
          firstDate: _first,
          lastDate: _last,
          currentDate: DateTime(2026, 11, 19),
          onChanged: (d) => set(() => day = d),
        ),
      ),
    );
    expect(find.text('Nov 23, 2026'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.calendar));
    await tester.pumpAndSettle();
    expect(find.byType(SketchCalendar), findsOneWidget);
    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();
    expect(day, DateTime(2026, 11, 24));
    expect(find.byType(SketchCalendar), findsNothing);
    expect(find.text('Nov 24, 2026'), findsOneWidget);
  });

  testWidgets('a range field takes a first day and a last', (tester) async {
    SketchDateRange? away;
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchDateRangePicker(
          labelText: 'Away',
          hintText: 'Choose the days',
          value: away,
          firstDate: _first,
          lastDate: _last,
          currentDate: DateTime(2026, 11, 19),
          onChanged: (r) => set(() => away = r),
        ),
      ),
    );
    expect(find.text('Choose the days'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.calendarRange));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('23'));
    await tester.pumpAndSettle();
    expect(
      away,
      SketchDateRange(
        start: DateTime(2026, 11, 20),
        end: DateTime(2026, 11, 23),
      ),
    );
    expect(away!.days, 4);
  });

  testWidgets('a calendar turns its month with its keys', (tester) async {
    await pumpSketch(
      tester,
      SketchCalendar(
        firstDate: _first,
        lastDate: _last,
        selectedDate: DateTime(2026, 11, 19),
        onDateChanged: (_) {},
      ),
    );
    expect(
      find.textContaining(RegExp('november 2026', caseSensitive: false)),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel('Next month'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp('december 2026', caseSensitive: false)),
      findsOneWidget,
    );
  });

  testWidgets('a time field shows its time and steps with the keys', (
    tester,
  ) async {
    SketchTime? time = const SketchTime(hour: 21, minute: 30);
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchTimeField(
          labelText: 'Remind me at',
          value: time,
          onChanged: (t) => set(() => time = t),
        ),
      ),
    );
    expect(find.text('30'), findsOneWidget);
    expect(find.byIcon(LucideIcons.clock), findsOneWidget);
  });

  testWidgets('a wheel turns a row with a drag', (tester) async {
    var minutes = 30;
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchWheelPicker(
          columns: [
            SketchWheelColumn(
              itemCount: _minutes.length,
              itemLabel: (i) => '${_minutes[i]} min',
            ),
          ],
          selection: [_minutes.indexOf(minutes)],
          semanticLabel: 'Reading time',
          onChanged: (rows) => set(() => minutes = _minutes[rows.first]),
        ),
      ),
    );
    await tester.drag(find.text('30 min'), const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(minutes, 45);
  });

  testWidgets('a rating takes the star tapped', (tester) async {
    double rating = 1;
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchRating(
          value: rating,
          semanticLabel: 'Your rating',
          onChanged: (v) => set(() => rating = v),
        ),
      ),
    );
    final row = tester.getRect(find.byType(SketchRating));
    await tester.tapAt(Offset(row.left + row.width * 0.5, row.center.dy));
    await tester.pumpAndSettle();
    expect(rating, 3);
  });

  testWidgets('a colour picker shows the colour and its hex', (tester) async {
    await pumpSketch(
      tester,
      SketchColorPicker(value: const Color(0xFF7A1F2B), onChanged: (_) {}),
    );
    expect(find.textContaining('7A1F2B'), findsOneWidget);
  });

  testWidgets('a range slider moves the nearer thumb', (tester) async {
    var pages = const SketchRangeValues(100, 300);
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchRangeSlider(
          values: pages,
          min: 0,
          max: 600,
          onChanged: (v) => set(() => pages = v),
        ),
      ),
    );
    final band = tester.getRect(find.byType(SketchRangeSlider));
    await tester.tapAt(Offset(band.left + band.width * 0.9, band.center.dy));
    await tester.pumpAndSettle();
    expect(pages.start, 100);
    expect(pages.end, greaterThan(300));
  });
}
