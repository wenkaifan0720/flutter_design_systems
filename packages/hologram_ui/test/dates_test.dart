// Row B's dates: the calendar and its span, the date, range, time and
// date-time fields; what a screen reader hears; the theme's slots; right to
// left, large text and rest.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:hologram_ui/src/parts/light_paint.dart';
import 'package:ui_core_test/guidelines.dart';

import 'support.dart';

final _today = DateTime(2026, 12, 11);
final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);

Widget _host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  double width = 360,
  Brightness brightness = Brightness.dark,
}) => Builder(
  // The scale above the app, as a platform's text size setting gives it.
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: HologramApp(
      brightness: brightness,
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

Iterable<HologramSurface> _surfaces(WidgetTester tester, Finder within) =>
    tester.widgetList<HologramSurface>(
      find.descendant(of: within, matching: find.byType(HologramSurface)),
    );

// The surface a day's figure stands on.
HologramSurface _dayFace(WidgetTester tester, String figure) => tester
    .widgetList<HologramSurface>(
      find.ancestor(
        of: find.text(figure),
        matching: find.byType(HologramSurface),
      ),
    )
    .first;

class _Dates extends StatelessWidget {
  const _Dates();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      HologramCalendar(
        firstDate: _first,
        lastDate: _last,
        currentDate: _today,
        selectedDate: DateTime(2026, 12, 18),
        onDateChanged: (_) {},
      ),
      const SizedBox(height: 16),
      HologramCalendar.range(
        firstDate: _first,
        lastDate: _last,
        currentDate: _today,
        selectedRange: HologramDateRange(
          start: DateTime(2026, 12, 14),
          end: DateTime(2026, 12, 18),
        ),
        onRangeChanged: (_) {},
      ),
      const SizedBox(height: 16),
      HologramDatePicker(
        labelText: 'Due',
        value: DateTime(2026, 12, 18),
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
      const SizedBox(height: 16),
      HologramDateRangePicker(
        labelText: 'Away',
        hintText: 'Pick the days',
        value: null,
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
      const SizedBox(height: 16),
      HologramTimeField(
        labelText: 'Remind me at',
        value: const HologramTime(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
      const SizedBox(height: 16),
      HologramDateTimePicker(
        labelText: 'Starts',
        value: DateTime(2026, 12, 14, 9, 30),
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    ],
  );
}

void main() {
  setUpAll(loadSora);

  group('calendar', () {
    testWidgets('a press chooses the day; the chosen day is the densest '
        'light, today a lit edge', (tester) async {
      DateTime? chosen;
      await tester.pumpWidget(
        _host(
          HologramCalendar(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectedDate: DateTime(2026, 12, 18),
            onDateChanged: (d) => chosen = d,
          ),
        ),
      );
      expect(find.text('December 2026'), findsOneWidget);
      expect(_dayFace(tester, '18').kind, HologramSurfaceKind.primary);
      expect(_dayFace(tester, '11').kind, HologramSurfaceKind.control);
      expect(_dayFace(tester, '12').kind, HologramSurfaceKind.quiet);
      await tester.tap(find.text('22'));
      expect(chosen, DateTime(2026, 12, 22));
    });

    testWidgets('two presses make a span, a band between its ends', (
      tester,
    ) async {
      HologramDateRange? span;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            HologramCalendar.range(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              selectedRange: span,
              onRangeChanged: (r) => setState(() => span = r),
            ),
          ),
        ),
      );
      await tester.tap(find.text('14'));
      await tester.pump();
      expect(span, isNull);
      await tester.tap(find.text('17'));
      await tester.pumpAndSettle();
      expect(
        span,
        HologramDateRange(
          start: DateTime(2026, 12, 14),
          end: DateTime(2026, 12, 17),
        ),
      );
      expect(_dayFace(tester, '14').kind, HologramSurfaceKind.primary);
      expect(_dayFace(tester, '17').kind, HologramSurfaceKind.primary);
      // A day inside stands on the band; a day outside the span does not.
      Finder bandOf(String day) => find.descendant(
        of: find
            .ancestor(of: find.text(day), matching: find.byType(Stack))
            .first,
        matching: find.byType(HologramLightPaint),
      );
      expect(bandOf('15'), findsOneWidget);
      expect(bandOf('20'), findsNothing);
    });

    testWidgets('a day the app rules out stays unchosen', (tester) async {
      DateTime? chosen;
      await tester.pumpWidget(
        _host(
          HologramCalendar(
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

    testWidgets('the keys move the day and Enter chooses it', (tester) async {
      DateTime? chosen;
      await tester.pumpWidget(
        _host(
          HologramCalendar(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectedDate: DateTime(2026, 12, 18),
            autofocus: true,
            onDateChanged: (d) => chosen = d,
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(chosen, DateTime(2026, 12, 19));
    });

    testWidgets('its type stops at 1.3 times', (tester) async {
      Future<double> width(double scale) async {
        await tester.pumpWidget(
          _host(
            HologramCalendar(
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onDateChanged: (_) {},
            ),
            textScale: scale,
            width: 800,
          ),
        );
        return tester.getSize(find.byType(HologramCalendar)).width;
      }

      final big = await width(1.3);
      expect(await width(3), big);
    });

    testWidgets('right to left, the month runs from the right', (tester) async {
      await tester.pumpWidget(
        _host(
          HologramCalendar(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onDateChanged: (_) {},
          ),
          direction: TextDirection.rtl,
        ),
      );
      expect(
        tester.getCenter(find.text('1').first).dx,
        greaterThan(tester.getCenter(find.text('2').first).dx),
      );
    });
  });

  group('date field', () {
    testWidgets('on a phone a day in the window lights at the press', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _host(
          HologramDatePicker(
            hintText: 'Pick a day',
            value: null,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.tap(find.text('Pick a day'));
      await tester.pumpAndSettle();
      final press = await tester.startGesture(
        tester.getCenter(find.text('24')),
      );
      // Nothing in the window scrolls, so no drag holds the press back.
      await tester.pump(const Duration(milliseconds: 16));
      expect(_dayFace(tester, '24').states, contains(WidgetState.pressed));
      await press.up();
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('it opens a calendar; a day closes it and fills it', (
      tester,
    ) async {
      DateTime? due;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            HologramDatePicker(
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
      expect(find.byType(HologramCalendar), findsOneWidget);
      await tester.tap(find.text('24'));
      await tester.pumpAndSettle();
      expect(due, DateTime(2026, 12, 24));
      expect(find.byType(HologramCalendar), findsNothing);
      expect(find.text('Dec 24, 2026'), findsOneWidget);
    });

    testWidgets('Clear empties a clearable field', (tester) async {
      DateTime? due = DateTime(2026, 12, 24);
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            HologramDatePicker(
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

    testWidgets('the label names it, the day is its value, an error speaks '
        'in danger', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          HologramDatePicker(
            labelText: 'Due back',
            value: DateTime(2026, 12, 24),
            errorText: 'Too late',
            firstDate: _first,
            lastDate: _last,
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Due back')), findsOneWidget);
      expect(find.text('Too late'), findsOneWidget);
      final well = _surfaces(tester, find.byType(HologramDatePicker)).first;
      expect(well.states, contains(WidgetState.error));
      handle.dispose();
    });

    testWidgets('off, it takes no press', (tester) async {
      await tester.pumpWidget(
        _host(
          HologramDatePicker(
            labelText: 'Locked',
            value: DateTime(2026, 12, 1),
            firstDate: _first,
            lastDate: _last,
            onChanged: null,
          ),
        ),
      );
      await tester.tap(find.text('Dec 1, 2026'));
      await tester.pumpAndSettle();
      expect(find.byType(HologramCalendar), findsNothing);
    });

    testWidgets('a range field gives both ends', (tester) async {
      HologramDateRange? away;
      await tester.pumpWidget(
        _host(
          HologramDateRangePicker(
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
        HologramDateRange(
          start: DateTime(2026, 12, 20),
          end: DateTime(2026, 12, 23),
        ),
      );
    });

    testWidgets('a wide view shows a range in two months', (tester) async {
      tester.view
        ..physicalSize = const Size(1000, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          HologramDateRangePicker(
            labelText: 'Away',
            hintText: 'Pick the days',
            value: null,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.tap(find.text('Pick the days'));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('January 2027'), findsOneWidget);
    });
  });

  group('time', () {
    testWidgets('it writes the time as the clock does', (tester) async {
      await tester.pumpWidget(
        _host(
          HologramTimeField(
            labelText: 'Remind me at',
            value: const HologramTime(hour: 20, minute: 30),
            alwaysUse24HourFormat: true,
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('20'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
    });

    testWidgets('in a row beside a label it is as wide as its figures', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Row(
            children: [
              const Expanded(child: Text('Reminder')),
              HologramTimeField(
                value: const HologramTime(hour: 9, minute: 5),
                alwaysUse24HourFormat: true,
                semanticLabel: 'Reminder',
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final field = tester.getSize(find.byType(HologramTimeField));
      expect(field.width, lessThan(200));
      expect(find.text('09'), findsOneWidget);
    });

    testWidgets('Up steps the segment the keys are on, which is lit', (
      tester,
    ) async {
      HologramTime? at = const HologramTime(hour: 20, minute: 30);
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            HologramTimeField(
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
      expect(
        find.ancestor(
          of: find.text('20'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is HologramSurface && w.kind == HologramSurfaceKind.segment,
          ),
        ),
        findsOneWidget,
      );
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
          HologramDateTimePicker(
            labelText: 'Starts',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (t) => starts = t,
          ),
        ),
      );
      await tester.tap(find.byType(HologramDateTimePicker));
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
          HologramDateTimePicker(
            labelText: 'Starts',
            value: DateTime(2026, 12, 14, 9, 30),
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (t) => starts = t,
          ),
        ),
      );
      await tester.tap(find.byType(HologramDateTimePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('16'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(starts, isNull);
      expect(find.text('OK'), findsNothing);
    });
  });

  testWidgets("the theme's slots style the calendar, the fields and the "
      'time', (tester) async {
    const magenta = Color(0xFFFF00FF);
    const look = RawStyle(foregroundColor: WidgetStatePropertyAll(magenta));
    for (final (slot, part) in <(String, Widget)>[
      (
        'calendarStyle',
        HologramCalendar(
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          onDateChanged: (_) {},
        ),
      ),
      (
        'datePickerStyle',
        HologramDatePicker(
          value: DateTime(2026, 12, 24),
          firstDate: _first,
          lastDate: _last,
          onChanged: (_) {},
        ),
      ),
      (
        'timeFieldStyle',
        HologramTimeField(
          value: const HologramTime(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
      ),
    ]) {
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) {
              final t = HologramTheme.of(context);
              return HologramTheme(
                data: switch (slot) {
                  'calendarStyle' => t.copyWith(calendarStyle: look),
                  'datePickerStyle' => t.copyWith(datePickerStyle: look),
                  _ => t.copyWith(timeFieldStyle: look),
                },
                child: part,
              );
            },
          ),
        ),
      );
      final painted = tester
          .widgetList<RichText>(find.byType(RichText))
          .any((r) => r.text.style?.color == magenta);
      expect(painted, isTrue, reason: slot);
    }
  });

  for (final (name, scale, direction) in [
    ('English', 1.0, TextDirection.ltr),
    ('large text', 2.0, TextDirection.ltr),
    ('right to left', 1.0, TextDirection.rtl),
  ]) {
    testWidgets('$name: the dates lay out and pass the shared checks', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(420, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(420, 2400),
            textScaler: TextScaler.linear(scale),
          ),
          child: HologramApp(
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: const _Dates(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
      await expectLater(tester, meetsGuideline(overflowGuideline));
      expect(tester.takeException(), isNull);
      // At rest nothing is scheduled: no frame of work.
      expect(tester.binding.hasScheduledFrame, isFalse);
      semantics.dispose();
    });
  }
}
