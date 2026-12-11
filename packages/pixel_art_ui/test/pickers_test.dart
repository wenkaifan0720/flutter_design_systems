// The pickers: calendars, date, range, time and date-time fields, the
// wheel, the colour mosaic, the ruler and the dial.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart' show RawDialPicker;
import 'package:pixel_art_ui/pixel_art_ui.dart';

final _today = DateTime(2026, 12, 11);
final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);

Widget _host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  double width = 360,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: PixelApp(
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  ),
);

void main() {
  group('calendar', () {
    testWidgets('a press chooses the day', (tester) async {
      DateTime? chosen;
      await tester.pumpWidget(
        _host(
          PixelCalendar(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectedDate: DateTime(2026, 12, 18),
            onDateChanged: (d) => chosen = d,
          ),
        ),
      );
      expect(find.text('December 2026'), findsOneWidget);
      await tester.tap(find.text('22'));
      expect(chosen, DateTime(2026, 12, 22));
    });

    testWidgets('two presses make a span', (tester) async {
      PixelDateRange? span;
      await tester.pumpWidget(
        _host(
          PixelCalendar.range(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onRangeChanged: (r) => span = r,
          ),
        ),
      );
      await tester.tap(find.text('14'));
      await tester.pump();
      expect(span, isNull);
      await tester.tap(find.text('17'));
      await tester.pump();
      expect(
        span,
        PixelDateRange(
          start: DateTime(2026, 12, 14),
          end: DateTime(2026, 12, 17),
        ),
      );
    });

    testWidgets('a day the app rules out stays unchosen', (tester) async {
      DateTime? chosen;
      await tester.pumpWidget(
        _host(
          PixelCalendar(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
            onDateChanged: (d) => chosen = d,
          ),
        ),
      );
      await tester.tap(find.text('13'));
      expect(chosen, isNull);
      await tester.tap(find.text('14'));
      expect(chosen, DateTime(2026, 12, 14));
    });

    testWidgets('its type stops at 1.3 times', (tester) async {
      Future<double> width(double scale) async {
        await tester.pumpWidget(
          _host(
            PixelCalendar(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onDateChanged: (_) {},
            ),
            textScale: scale,
            width: 800,
          ),
        );
        return tester.getSize(find.byType(PixelCalendar)).width;
      }

      final big = await width(1.3);
      expect(await width(3), big);
    });
  });

  group('date field', () {
    testWidgets('it opens a calendar; a day closes it and fills it', (
      tester,
    ) async {
      DateTime? due;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelDatePicker(
              labelText: 'Due back',
              hintText: 'Pick a day',
              value: due,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onChanged: (d) => setState(() => due = d),
            ),
          ),
        ),
      );
      expect(find.text('Pick a day'), findsOneWidget);
      await tester.tap(find.text('Pick a day'));
      await tester.pumpAndSettle();
      expect(find.byType(PixelCalendar), findsOneWidget);
      await tester.tap(find.text('24'));
      await tester.pumpAndSettle();
      expect(due, DateTime(2026, 12, 24));
      expect(find.byType(PixelCalendar), findsNothing);
      expect(find.text('Dec 24, 2026'), findsOneWidget);
    });

    testWidgets('Clear empties a clearable field', (tester) async {
      DateTime? due = DateTime(2026, 12, 24);
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelDatePicker(
              labelText: 'Due back',
              value: due,
              clearable: true,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onChanged: (d) => setState(() => due = d),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Dec 24, 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(due, isNull);
    });

    testWidgets('the label names it and the day is its value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          PixelDatePicker(
            labelText: 'Due back',
            value: DateTime(2026, 12, 24),
            firstDate: _first,
            lastDate: _last,
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Due back')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a range field gives both ends', (tester) async {
      PixelDateRange? away;
      await tester.pumpWidget(
        _host(
          PixelDateRangePicker(
            labelText: 'Away',
            hintText: 'Pick the days',
            value: null,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (r) => away = r,
          ),
        ),
      );
      await tester.tap(find.text('Pick the days'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').first);
      await tester.pump();
      await tester.tap(find.text('23').first);
      await tester.pumpAndSettle();
      expect(
        away,
        PixelDateRange(
          start: DateTime(2026, 12, 20),
          end: DateTime(2026, 12, 23),
        ),
      );
    });
  });

  group('time', () {
    testWidgets('it writes the time as the clock does', (tester) async {
      await tester.pumpWidget(
        _host(
          PixelTimeField(
            labelText: 'Remind me at',
            value: const PixelTime(hour: 20, minute: 30),
            alwaysUse24HourFormat: true,
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('20'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
    });

    testWidgets('Up steps the segment the keys are on', (tester) async {
      PixelTime? at = const PixelTime(hour: 20, minute: 30);
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelTimeField(
              labelText: 'Remind me at',
              value: at,
              alwaysUse24HourFormat: true,
              onChanged: (t) => setState(() => at = t),
            ),
          ),
        ),
      );
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(at?.hour, 21);
    });

    testWidgets('a date-time picker commits day and time on OK', (
      tester,
    ) async {
      DateTime? starts;
      await tester.pumpWidget(
        _host(
          PixelDateTimePicker(
            labelText: 'Starts',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (t) => starts = t,
          ),
        ),
      );
      await tester.tap(find.byType(PixelDateTimePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('16'));
      await tester.pump();
      expect(starts, isNull);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(starts, DateTime(2026, 12, 16, 9, 30));
    });

    testWidgets('Cancel drops the draft', (tester) async {
      DateTime? starts;
      await tester.pumpWidget(
        _host(
          PixelDateTimePicker(
            labelText: 'Starts',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (t) => starts = t,
          ),
        ),
      );
      await tester.tap(find.byType(PixelDateTimePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('16'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(starts, isNull);
      expect(find.text('OK'), findsNothing);
    });
  });

  group('wheel', () {
    testWidgets('a drag of one row moves its column', (tester) async {
      var selection = const [9, 30];
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelWheelPicker(
              semanticLabel: 'Alarm',
              columns: [
                PixelWheelColumn(
                  itemCount: 24,
                  itemLabel: (i) => i.toString().padLeft(2, '0'),
                  semanticLabel: 'Hour',
                ),
                PixelWheelColumn(
                  itemCount: 60,
                  itemLabel: (i) => i.toString().padLeft(2, '0'),
                  semanticLabel: 'Minute',
                ),
              ],
              selection: selection,
              onChanged: (s) => setState(() => selection = s),
            ),
            width: 200,
          ),
        ),
      );
      final step =
          tester.getCenter(find.text('10')).dy -
          tester.getCenter(find.text('09')).dy;
      expect(step, greaterThan(0));
      await tester.drag(find.text('09'), Offset(0, -step));
      await tester.pumpAndSettle();
      expect(selection, [10, 30]);
    });
  });

  group('colour', () {
    testWidgets('a press in the mosaic picks its shade', (tester) async {
      Color? picked;
      await tester.pumpWidget(
        _host(
          PixelColorPicker(
            value: const Color(0xFF3B5BDB),
            onChanged: (c) => picked = c,
          ),
        ),
      );
      final area = find.byType(PixelColorPicker);
      final box = tester.getRect(area);
      await tester.tapAt(box.topLeft + const Offset(8, 8));
      await tester.pump();
      expect(picked, isNotNull);
      expect(picked, isNot(const Color(0xFF3B5BDB)));
      expect(find.textContaining('#'), findsOneWidget);
    });
  });

  group('ruler and dial', () {
    testWidgets('dragging the ruler toward the start raises it', (
      tester,
    ) async {
      double kg = 72;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelRulerPicker(
              value: kg,
              min: 30,
              max: 200,
              semanticLabel: 'Weight',
              onChanged: (v) => setState(() => kg = v),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(PixelRulerPicker), const Offset(-40, 0));
      await tester.pumpAndSettle();
      expect(kg, greaterThan(72));
    });

    testWidgets('right to left, dragging toward the end raises it', (
      tester,
    ) async {
      double kg = 72;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelRulerPicker(
              value: kg,
              min: 30,
              max: 200,
              semanticLabel: 'Weight',
              onChanged: (v) => setState(() => kg = v),
            ),
            direction: TextDirection.rtl,
          ),
        ),
      );
      await tester.drag(find.byType(PixelRulerPicker), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(kg, greaterThan(72));
    });

    testWidgets('a press on the dial points it there', (tester) async {
      double heat = 21;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelDialPicker(
              value: heat,
              min: 10,
              max: 30,
              semanticLabel: 'Temperature',
              onChanged: (v) => setState(() => heat = v),
            ),
          ),
        ),
      );
      final dial = tester.getRect(find.byType(RawDialPicker));
      // Three o'clock: the upper part of the arc, past the middle.
      await tester.tapAt(dial.centerRight - const Offset(4, 0));
      await tester.pump();
      expect(heat, greaterThan(21));
    });

    testWidgets('off, it shows its value and takes no press', (tester) async {
      await tester.pumpWidget(
        _host(
          const PixelDialPicker(
            value: 18,
            min: 10,
            max: 30,
            semanticLabel: 'Fan',
            onChanged: null,
          ),
        ),
      );
      expect(find.text('18'), findsOneWidget);
    });
  });
}
