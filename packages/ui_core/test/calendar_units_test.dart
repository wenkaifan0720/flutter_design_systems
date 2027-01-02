// Whole weeks, months, quarters and years in a calendar, the way from the days up
// to the years, and the numbers of weeks.
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// What a calendar draws: a cell's words, with * while it is selected, = in a range,
// ~ in a preview, < with the keyboard on it and - while it is disabled.
String _marks(RawCalendarDayDetails day, Set<WidgetState> states) => [
  day.label,
  if (day.selected) '*',
  if (day.inRange) '=',
  if (day.inPreview) '~',
  if (day.isToday) '!',
  if (states.contains(WidgetState.focused)) '<',
  if (!day.enabled) '-',
].join();

void main() {
  // A Thursday.
  final today = DateTime(2026, 11, 12);

  RawCalendarController calendar(
    RawCalendarUnit unit, {
    RawCalendarMode mode = RawCalendarMode.single,
    DateTime? first,
    DateTime? last,
    DateTime? selected,
    bool Function(DateTime day)? selectable,
  }) {
    final c = RawCalendarController(
      firstDate: first ?? DateTime(1950),
      lastDate: last ?? DateTime(2040, 12, 31),
      unit: unit,
      mode: mode,
      currentDate: today,
      selectedDate: selected,
      selectable: selectable,
    );
    addTearDown(c.dispose);
    return c;
  }

  var changes = <DateTime>[];
  // What the calendar drew last, by the date.
  final details = <DateTime, RawCalendarDayDetails>{};

  // The labels of those drawn for which [test] is true.
  String labelsWhere(bool Function(RawCalendarDayDetails day) test) => [
    for (final day in details.values)
      if (test(day)) day.label,
  ].join(' ');

  Future<void> show(
    WidgetTester t,
    RawCalendarController c, {
    Locale locale = const Locale('en'),
    int months = 1,
    double width = 350,
    int? periodColumns,
    int? firstWeekday,
    bool? showWeekNumbers,
    List<RawNamedDateRange>? ranges,
    TextDirection direction = TextDirection.ltr,
  }) async {
    changes = [];
    details.clear();
    await t.pumpWidget(
      harness(
        Localizations(
          locale: locale,
          delegates: [
            ...RawWidgetsLocalizations.delegates,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: width,
                child: Column(
                  children: [
                    if (ranges != null)
                      RawNamedDateRanges(
                        controller: c,
                        ranges: ranges,
                        firstWeekday: firstWeekday,
                        rangeBuilder: (context, range) => RawButton(
                          focusNode: range.focusNode,
                          onPressed: range.onPressed,
                          builder: (context, states, _) => Text(
                            '${range.label}'
                            '${range.selected ? ' *' : ''}'
                            '${range.range == null ? ' -' : ''}',
                          ),
                        ),
                      ),
                    RawCalendarDatePicker(
                      controller: c,
                      months: months,
                      periodColumns: periodColumns ?? 3,
                      firstWeekday: firstWeekday,
                      showWeekNumbers: showWeekNumbers,
                      autofocus: true,
                      onChanged: changes.add,
                      headerBuilder: (context, header) => Wrap(
                        children: [
                          for (final (name, press) in [
                            (header.previousLabel, header.previous),
                            (header.label, header.zoomOut),
                            (header.nextLabel, header.next),
                          ])
                            GestureDetector(
                              onTap: press,
                              child: Text(
                                name,
                                key: ValueKey(press == null ? 'off' : 'on'),
                              ),
                            ),
                        ],
                      ),
                      weekNumberBuilder: (context, week, label) =>
                          Text('#$label'),
                      dayBuilder: (context, day, states) {
                        details[day.date] = day;
                        return SizedBox(
                          height: 40,
                          child: Center(child: Text(_marks(day, states))),
                        );
                      },
                      weekBuilder: (context, week, states, days) => DecoratedBox(
                        key: ValueKey(
                          'week${week.selected ? '*' : ''}${states.contains(WidgetState.focused) ? '<' : ''}'
                          '${states.contains(WidgetState.hovered) ? '^' : ''}',
                        ),
                        decoration: const BoxDecoration(),
                        child: days,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  List<String> drawn(WidgetTester t) => [
    for (final text in t.widgetList<Text>(find.byType(Text))) text.data!,
  ];
  // The cells under the header.
  String cells(WidgetTester t) => drawn(t).skip(3).join(' ');
  // The cells that have [mark].
  String marked(WidgetTester t, String mark) =>
      drawn(t).skip(3).where((text) => text.contains(mark)).join(' ');
  Future<void> press(WidgetTester t, String text) async {
    await t.tap(
      find.textContaining(RegExp('^${RegExp.escape(text)}[*=~!<-]*\$')),
    );
    await t.pumpAndSettle();
  }

  Future<void> keys(WidgetTester t, List<LogicalKeyboardKey> pressed) async {
    for (final key in pressed) {
      await t.sendKeyEvent(key);
    }
    await t.pumpAndSettle();
  }

  const left = LogicalKeyboardKey.arrowLeft;
  const right = LogicalKeyboardKey.arrowRight;
  const up = LogicalKeyboardKey.arrowUp;
  const down = LogicalKeyboardKey.arrowDown;
  const home = LogicalKeyboardKey.home;
  const end = LogicalKeyboardKey.end;
  const enter = LogicalKeyboardKey.enter;
  const pageUp = LogicalKeyboardKey.pageUp;
  const pageDown = LogicalKeyboardKey.pageDown;

  Future<void> shifted(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(key);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pumpAndSettle();
  }

  group('the number of a week', () {
    ({int year, int number}) on(String day, [int first = DateTime.monday]) =>
        rawWeekOf(DateTime.parse(day), firstWeekday: first);

    test('from Monday is that of ISO 8601', () {
      expect(on('2026-11-16'), (year: 2026, number: 47));
      expect(on('2026-12-28'), (year: 2026, number: 53));
      expect(on('2027-01-03'), (year: 2026, number: 53));
      expect(on('2027-01-04'), (year: 2027, number: 1));
      expect(on('2024-12-30'), (year: 2025, number: 1));
      expect(on('2023-01-01'), (year: 2022, number: 52));
    });

    test('from another day is counted from 1 January', () {
      const sunday = DateTime.sunday;
      expect(on('2026-12-26', sunday), (year: 2026, number: 52));
      expect(on('2026-12-27', sunday), (year: 2027, number: 1));
      expect(on('2027-01-02', sunday), (year: 2027, number: 1));
      expect(on('2027-01-03', sunday), (year: 2027, number: 2));
      expect(on('2027-01-01', DateTime.saturday), (year: 2027, number: 1));
    });

    test('goes up by one each week, or begins again', () {
      for (var first = DateTime.monday; first <= DateTime.sunday; first++) {
        var before = rawWeekOf(DateTime(1999, 12, 31), firstWeekday: first);
        for (var i = 1; i < 366 * 30; i++) {
          final day = DateTime(1999, 12, 31 + i);
          final week = rawWeekOf(day, firstWeekday: first);
          expect(
            week,
            day.weekday != first
                ? before
                : anyOf(
                    (year: before.year, number: before.number + 1),
                    (year: before.year + 1, number: 1),
                  ),
            reason: '$day',
          );
          expect(week.number, inInclusiveRange(1, 53));
          before = week;
        }
      }
    });
  });

  group('months', () {
    testWidgets('a press selects one, by its first day', (t) async {
      final c = calendar(RawCalendarUnit.month);
      await show(t, c);
      expect(drawn(t).take(3), ['Previous year', '2026', 'Next year']);
      expect(cells(t), 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov! Dec');
      await press(t, 'Mar');
      expect(c.selectedDate, DateTime(2026, 3));
      expect(changes, [DateTime(2026, 3)]);
      expect(marked(t, '*'), 'Mar*');
      await press(t, 'Next year');
      expect(drawn(t)[1], '2027');
      expect(marked(t, '*'), '');
    });

    testWidgets('any day of it can be given', (t) async {
      final c = calendar(
        RawCalendarUnit.month,
        selected: DateTime(2025, 2, 28),
      );
      await show(t, c);
      expect(c.selectedDate, DateTime(2025, 2));
      expect(drawn(t)[1], '2025');
      expect(marked(t, '*'), 'Feb*');
    });

    testWidgets('one counts as soon as one of its days does', (t) async {
      final asked = <DateTime>{};
      final c = calendar(
        RawCalendarUnit.month,
        first: DateTime(2026, 3, 31),
        last: DateTime(2026, 11),
        selectable: (day) {
          asked.add(day);
          return day.month != 7;
        },
      );
      await show(t, c);
      expect(marked(t, '-'), 'Jan- Feb- Jul- Dec-');
      expect(asked, {for (var m = 3; m <= 11; m++) DateTime(2026, m)});
      expect(c.canGoBack || c.canGoForward(), isFalse);
      await press(t, 'Jul');
      expect(c.selectedDate, isNull);
      await press(t, 'Nov');
      expect(c.selectedDate, DateTime(2026, 11));
    });

    testWidgets('a range has whole months', (t) async {
      final c = calendar(RawCalendarUnit.month, mode: RawCalendarMode.range);
      await show(t, c);
      await press(t, 'Jan');
      expect(c.selectedRange, RawDateRange(DateTime(2026)));
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: t.getCenter(find.text('Mar')));
      await t.pumpAndSettle();
      expect(c.preview, RawDateRange(DateTime(2026), DateTime(2026, 3, 31)));
      expect(marked(t, '~'), 'Jan*~ Feb~ Mar~');
      await press(t, 'Mar');
      expect(
        c.selectedRange,
        RawDateRange(DateTime(2026), DateTime(2026, 3, 31)),
      );
      expect(marked(t, '='), 'Jan*= Feb= Mar*=');
      // One month alone is a range too.
      await press(t, 'Feb');
      await press(t, 'Feb');
      expect(
        c.selectedRange,
        RawDateRange(DateTime(2026, 2), DateTime(2026, 2, 28)),
      );
    });

    testWidgets('several, each of them once', (t) async {
      final c = calendar(RawCalendarUnit.month, mode: RawCalendarMode.multiple);
      await show(t, c);
      await press(t, 'May');
      await press(t, 'Jan');
      expect(c.selectedDates, [DateTime(2026), DateTime(2026, 5)]);
      c.select(DateTime(2026, 5, 20));
      expect(c.selectedDates, [DateTime(2026)]);
    });

    testWidgets('the keys go by a month, a row and a year', (t) async {
      final c = calendar(RawCalendarUnit.month);
      await show(t, c);
      Future<void> go(List<LogicalKeyboardKey> pressed, String to) async {
        await keys(t, pressed);
        expect('${drawn(t)[1]} ${marked(t, '<')}', to);
      }

      await go([left], '2026 Oct<');
      await go([up], '2026 Jul<');
      await go([end], '2026 Sep<');
      await go([home], '2026 Jul<');
      await go([down, down], '2027 Jan<');
      await go([left], '2026 Dec<');
      await go([pageDown], '2027 Dec<');
      await go([pageUp, pageUp], '2025 Dec<');
      await shifted(t, pageUp);
      expect(drawn(t)[1], '2015');
      await go([enter], '2015 Dec*<');
      expect(changes, [DateTime(2015, 12)]);
    });

    testWidgets('from right to left the keys follow the page', (t) async {
      final c = calendar(RawCalendarUnit.month);
      await show(t, c, direction: TextDirection.rtl);
      await keys(t, [left]);
      expect(marked(t, '<'), 'Dec<');
      expect(
        t.getCenter(find.text('Jan')).dx,
        greaterThan(t.getCenter(find.text('Feb')).dx),
      );
    });

    testWidgets('fewer stand in a row where the words are wide, and the keys '
        'know', (t) async {
      final c = calendar(RawCalendarUnit.month);
      await show(t, c, width: 120);
      expect(
        t.getTopLeft(find.text('Mar')).dy,
        greaterThan(t.getTopLeft(find.text('Feb')).dy),
      );
      await keys(t, [up]);
      expect(marked(t, '<'), 'Sep<');
      await show(t, c, width: 60);
      await keys(t, [up, end]);
      expect(marked(t, '<'), 'Aug<');
      expect(t.takeException(), isNull);
    });

    testWidgets('the band of a range ends with each row', (t) async {
      final c = calendar(RawCalendarUnit.month, mode: RawCalendarMode.range)
        ..select(DateTime(2026, 2))
        ..select(DateTime(2026, 8));
      await show(t, c);
      expect(labelsWhere((day) => day.isChosen), 'Feb Aug');
      expect(labelsWhere((day) => day.inBand), 'Feb Mar Apr May Jun Jul Aug');
      expect(labelsWhere((day) => day.isRowStart), 'Jan Apr Jul Oct');
      expect(labelsWhere((day) => day.isRowEnd), 'Mar Jun Sep Dec');
      // Two in a row, which only the layout tells.
      await show(t, c, width: 200);
      await t.pump();
      expect(labelsWhere((day) => day.isRowStart), 'Jan Mar May Jul Sep Nov');
      await show(t, c);
      await t.pump();
      expect(labelsWhere((day) => day.isRowStart), 'Jan Apr Jul Oct');
      // One month alone has no band.
      c
        ..select(DateTime(2026, 5))
        ..select(DateTime(2026, 5));
      await t.pump();
      expect(labelsWhere((day) => day.isChosen), 'May');
      expect(labelsWhere((day) => day.inBand), '');
    });

    testWidgets('as many stand in a row as the design system says', (t) async {
      final c = calendar(RawCalendarUnit.month);
      double rowOf(String name) => t.getCenter(find.text(name)).dy;
      for (final (columns, last, next) in [
        (3, 'Mar', 'Apr'),
        (4, 'Apr', 'May'),
      ]) {
        await show(t, c, periodColumns: columns);
        expect(rowOf(last), rowOf('Jan'), reason: '$columns in a row');
        expect(
          rowOf(next),
          greaterThan(rowOf('Jan')),
          reason: '$columns in a row',
        );
      }
      // The arrow down goes to the one below: from November to July and back.
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.pump();
      expect(c.focusedDay, DateTime(2026, 7, 12));
      // Where four don't fit, three do, though not in the words of each language.
      await show(t, c, periodColumns: 4, width: 200);
      expect(rowOf('Mar'), rowOf('Jan'));
      expect(rowOf('Apr'), greaterThan(rowOf('Jan')));
    });

    testWidgets('have room in every language with text twice as large', (
      t,
    ) async {
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      for (final locale in RawWidgetsLocalizations.supportedLocales) {
        for (final unit in [
          RawCalendarUnit.month,
          RawCalendarUnit.quarter,
          RawCalendarUnit.year,
        ]) {
          await show(t, calendar(unit), locale: locale, width: 300);
          expect(t.takeException(), isNull, reason: '$locale $unit');
          for (final text in find.byType(Text).evaluate().skip(3)) {
            final box = text.renderObject! as RenderBox;
            expect(
              box.size.height,
              lessThan(1.5 * box.getMinIntrinsicHeight(double.infinity)),
              reason: '$locale $unit: in one line',
            );
          }
        }
      }
    });

    testWidgets('two years side by side', (t) async {
      final c = calendar(RawCalendarUnit.month, last: DateTime(2026, 12, 31));
      await show(t, c, months: 2, width: 700);
      expect(find.text('2025'), findsOneWidget);
      expect(find.text('2026'), findsOneWidget);
    });

    testWidgets('a range opens where there is more to choose', (t) async {
      // Today is in November 2026.
      Future<DateTime> opened(
        RawCalendarUnit unit, {
        required DateTime first,
        required DateTime last,
        int months = 2,
        RawCalendarMode mode = RawCalendarMode.range,
        DateTime? initialMonth,
        RawDateRange? range,
      }) async {
        final c = RawCalendarController(
          firstDate: first,
          lastDate: last,
          currentDate: today,
          unit: unit,
          mode: mode,
          initialMonth: initialMonth,
          selectedRange: range,
        );
        addTearDown(c.dispose);
        await show(t, c, months: months, width: 1200);
        final month = c.month;
        // With room for one month only it shows today's.
        if (initialMonth == null && range == null) {
          await show(t, c, width: 400);
          expect(
            c.month,
            unit == RawCalendarUnit.day ? DateTime(2026, 11) : DateTime(2026),
          );
        }
        await t.pumpWidget(const SizedBox());
        return month;
      }

      const day = RawCalendarUnit.day, month = RawCalendarUnit.month;
      final report = (first: DateTime(2024), last: DateTime(2027, 12, 31));
      final stay = (first: DateTime(2026, 11), last: DateTime(2027, 12, 31));
      expect(
        await opened(day, first: report.first, last: report.last),
        DateTime(2026, 10),
      );
      expect(
        await opened(month, first: report.first, last: report.last),
        DateTime(2025),
      );
      expect(
        await opened(day, first: report.first, last: report.last, months: 3),
        DateTime(2026, 9),
      );
      expect(
        await opened(day, first: stay.first, last: stay.last),
        DateTime(2026, 11),
      );
      // Days of one's own are shown as they are, and a single day isn't a range.
      expect(
        await opened(
          day,
          first: report.first,
          last: report.last,
          initialMonth: DateTime(2026, 11),
        ),
        DateTime(2026, 11),
      );
      expect(
        await opened(
          day,
          first: report.first,
          last: report.last,
          range: RawDateRange(DateTime(2026, 11, 2), DateTime(2026, 11, 8)),
        ),
        DateTime(2026, 11),
      );
      expect(
        await opened(
          day,
          first: report.first,
          last: report.last,
          mode: RawCalendarMode.single,
        ),
        DateTime(2026, 11),
      );
    });

    testWidgets('each header of several can turn either way', (t) async {
      final c = calendar(RawCalendarUnit.day);
      final headers = <int, RawCalendarHeaderDetails>{};
      await t.pumpWidget(
        harness(
          RawCalendarDatePicker(
            controller: c,
            months: 2,
            headerBuilder: (context, header) {
              headers[header.index] = header;
              return Text(header.label);
            },
            dayBuilder: (context, day, states) => Text(day.label),
          ),
        ),
      );
      expect(headers.keys, [0, 1]);
      expect(headers[0]!.unit, RawCalendarUnit.day);
      expect(headers[0]!.next, isNull);
      expect(headers[1]!.previous, isNull);
      headers[0]!.turnForward!();
      await t.pump();
      expect(c.month, DateTime(2026, 12));
      headers[1]!.turnBack!();
      await t.pump();
      expect(c.month, DateTime(2026, 11));
      // Also over the years, which aren't the controller's own pages.
      headers[1]!.zoomOut!();
      await t.pump();
      expect(headers[0]!.unit, RawCalendarUnit.month);
      headers[1]!.turnBack!();
      await t.pump();
      expect(
        [for (final header in headers.values) header.label],
        ['2025', '2026'],
      );
      expect(c.month, DateTime(2026, 11));
    });

    testWidgets('a screen reader hears each with its year', (t) async {
      final handle = t.ensureSemantics();
      await show(t, calendar(RawCalendarUnit.month, selected: today));
      final node = t.getSemantics(find.text('Nov*!')).getSemanticsData();
      expect(node.label, 'November 2026');
      expect(node.flagsCollection.isSelected, Tristate.isTrue);
      t.takeAnnouncements();
      await keys(t, [right]);
      expect(
        [for (final a in t.takeAnnouncements()) a.message],
        ['December 2026'],
      );
      handle.dispose();
    });
  });

  group('quarters and years', () {
    testWidgets('a quarter', (t) async {
      final c = calendar(RawCalendarUnit.quarter, mode: RawCalendarMode.range);
      await show(t, c);
      expect(cells(t), 'Q1 Q2 Q3 Q4!');
      await press(t, 'Q2');
      await press(t, 'Q3');
      expect(
        c.selectedRange,
        RawDateRange(DateTime(2026, 4), DateTime(2026, 9, 30)),
      );
      await keys(t, [right, right]);
      expect('${drawn(t)[1]} ${marked(t, '<')}', '2027 Q1<');
    });

    testWidgets('a year', (t) async {
      final c = calendar(RawCalendarUnit.year);
      await show(t, c);
      expect(drawn(t).take(3), ['Previous page', '2016 – 2027', 'Next page']);
      expect(
        cells(t),
        '2016 2017 2018 2019 2020 2021 2022 2023 2024 2025 2026! 2027',
      );
      await press(t, '2019');
      expect(c.selectedDate, DateTime(2019));
      await keys(t, [pageUp]);
      expect('${drawn(t)[1]} ${marked(t, '<')}', '2004 – 2015 2007<');
    });
  });

  group('weeks', () {
    testWidgets('a press on any of its days selects it', (t) async {
      final c = calendar(RawCalendarUnit.week);
      await show(t, c, firstWeekday: DateTime.monday);
      await press(t, '18');
      expect(c.selectedDate, DateTime(2026, 11, 16));
      expect(marked(t, '='), '16*= 17= 18= 19= 20= 21= 22*=');
      // The last week of a month has days of the next one.
      await t.tap(find.text('30').last);
      await t.pumpAndSettle();
      expect(c.selectedDate, DateTime(2026, 11, 30));
      expect(marked(t, '='), '30*= 1= 2= 3= 4= 5= 6*=');
    });

    testWidgets('it begins as the language has it', (t) async {
      final c = calendar(RawCalendarUnit.week, selected: today);
      await show(t, c);
      expect(c.selectedDate, DateTime(2026, 11, 8));
      await show(t, c, locale: const Locale('de'));
      expect(c.selectedDate, DateTime(2026, 11, 9));
    });

    test('until a calendar shows it, it is the day that was given', () {
      // Where weeks begin on Sunday, a title over the calendar would else name
      // the week before.
      final sunday = DateTime(2026, 11, 8);
      expect(
        calendar(RawCalendarUnit.week, selected: sunday).selectedDate,
        sunday,
      );
      final range = RawDateRange(sunday, DateTime(2026, 11, 21));
      final c = RawCalendarController(
        unit: RawCalendarUnit.week,
        mode: RawCalendarMode.range,
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        selectedRange: range,
      );
      addTearDown(c.dispose);
      expect(c.selectedRange, range);
    });

    testWidgets('what is round a week knows whether it is chosen', (t) async {
      await show(t, calendar(RawCalendarUnit.week, selected: today));
      expect(
        find.ancestor(
          of: find.text('11='),
          matching: find.byKey(const ValueKey('week*')),
        ),
        findsOneWidget,
      );
    });

    test('a date of the app is found in the week that is selected', () {
      final c = calendar(RawCalendarUnit.week, selected: today);
      expect(c.isSelected(today), isTrue);
      expect(c.isSelected(DateTime(2026, 11, 9)), isTrue);
      expect(c.isSelected(DateTime(2026, 11, 16)), isFalse);
      final range = calendar(RawCalendarUnit.month, mode: RawCalendarMode.range)
        ..select(DateTime(2026, 2));
      expect(range.isSelected(DateTime(2026, 2, 9)), isTrue);
      expect(range.isSelected(DateTime(2026, 3)), isFalse);
      range.select(DateTime(2026, 4));
      expect(range.isSelected(DateTime(2026, 3, 9)), isTrue);
      expect(range.isSelected(DateTime(2026, 5)), isFalse);
    });

    testWidgets('a range of weeks over the end of a year', (t) async {
      final c = calendar(RawCalendarUnit.week, mode: RawCalendarMode.range);
      await show(t, c, firstWeekday: DateTime.monday);
      c
        ..select(DateTime(2026, 12, 23))
        ..select(DateTime(2027));
      expect(
        c.selectedRange,
        RawDateRange(DateTime(2026, 12, 21), DateTime(2027, 1, 3)),
      );
    });

    testWidgets('a range has its first and its last week chosen whole', (
      t,
    ) async {
      final c = calendar(RawCalendarUnit.week, mode: RawCalendarMode.range);
      await show(t, c, firstWeekday: DateTime.monday);
      c
        ..select(DateTime(2026, 11, 3))
        ..select(DateTime(2026, 11, 18));
      await t.pump();
      expect(
        labelsWhere((day) => day.isChosen),
        '2 3 4 5 6 7 8 16 17 18 19 20 21 22',
      );
      expect(
        labelsWhere((day) => day.inBand && !day.isChosen),
        '9 10 11 12 13 14 15',
      );
      expect(labelsWhere((day) => day.isRowStart), '26 2 9 16 23 30');
    });

    testWidgets('numbers show by themselves where it begins on Monday', (
      t,
    ) async {
      final c = calendar(RawCalendarUnit.week);
      await show(t, c, locale: const Locale('de'));
      expect(marked(t, '#'), '#44 #45 #46 #47 #48 #49');
      await show(t, c);
      expect(marked(t, '#'), '');
      await show(t, c, showWeekNumbers: true);
      expect(marked(t, '#'), '#45 #46 #47 #48 #49');
      final days = calendar(RawCalendarUnit.day);
      await show(t, days, locale: const Locale('de'));
      expect(marked(t, '#'), '');
      await show(t, days, locale: const Locale('de'), showWeekNumbers: true);
      expect(marked(t, '#'), '#44 #45 #46 #47 #48 #49');
    });

    testWidgets('the keys go by a week, and the row shows it', (t) async {
      final c = calendar(RawCalendarUnit.week);
      await show(t, c, firstWeekday: DateTime.monday);
      await keys(t, [down]);
      expect(c.focusedDay, DateTime(2026, 11, 19));
      expect(find.byKey(const ValueKey('week<')), findsOneWidget);
      await keys(t, [right, left, left]);
      expect(c.focusedDay, DateTime(2026, 11, 12));
      await keys(t, [home, end]);
      expect(c.focusedDay, DateTime(2026, 11, 12));
      await keys(t, [enter]);
      expect(changes, [DateTime(2026, 11, 9)]);
      await keys(t, [pageDown]);
      expect(drawn(t)[1], 'December 2026');
    });

    testWidgets('a mouse lights the whole row', (t) async {
      await show(t, calendar(RawCalendarUnit.week));
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: t.getCenter(find.text('18')));
      await t.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.text('20'),
          matching: find.byKey(const ValueKey('week^')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a screen reader hears it once, with its number', (t) async {
      final handle = t.ensureSemantics();
      await show(
        t,
        calendar(RawCalendarUnit.week),
        firstWeekday: DateTime.monday,
      );
      expect(
        find.bySemanticsLabel('Week 47 of 2026, Nov 16, 2026 to Nov 22, 2026'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp(r'^1?8$|Wednesday')), findsNothing);
      handle.dispose();
    });
  });

  group('the way up', () {
    testWidgets('from the days to a month of another year', (t) async {
      final c = calendar(RawCalendarUnit.day, selected: DateTime(2026, 11, 30));
      await show(t, c);
      final height = t.getSize(find.byType(RawCalendarDatePicker)).height;
      await press(t, 'November 2026');
      expect(drawn(t).take(3), ['Previous year', '2026', 'Next year']);
      expect(marked(t, '*'), 'Nov*!');
      // What it stands in keeps its size.
      expect(t.getSize(find.byType(RawCalendarDatePicker)).height, height);
      await press(t, '2026');
      expect(drawn(t)[1], '2016 – 2027');
      await press(t, 'Previous page');
      await press(t, 'Previous page');
      await press(t, '1993');
      expect(drawn(t)[1], '1993');
      await press(t, 'Feb');
      expect(drawn(t)[1], 'February 1993');
      // Nothing was selected on the way.
      expect(c.selectedDate, DateTime(2026, 11, 30));
      expect(changes, isEmpty);
      expect(c.focusedDay, DateTime(1993, 2, 28));
      await press(t, '14');
      expect(changes, [DateTime(1993, 2, 14)]);
    });

    testWidgets('a mouse that leaves the months changes nothing', (t) async {
      final c = calendar(RawCalendarUnit.day, mode: RawCalendarMode.range);
      await show(t, c);
      await press(t, '16');
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: t.getCenter(find.text('20')));
      await t.pumpAndSettle();
      expect(c.preview, isNotNull);
      await press(t, 'November 2026');
      expect(marked(t, '*'), 'Nov*!');
      await mouse.moveTo(t.getCenter(find.text('Mar')));
      await mouse.moveTo(const Offset(795, 595));
      await t.pumpAndSettle();
      expect(drawn(t)[1], '2026');
      // The month that was there is there again.
      await press(t, 'Nov');
      expect(drawn(t)[1], 'November 2026');
      expect(c.selectedRange, RawDateRange(DateTime(2026, 11, 16)));
    });

    testWidgets('with the keyboard alone', (t) async {
      final c = calendar(RawCalendarUnit.day);
      await show(t, c);
      await press(t, 'November 2026');
      t.takeAnnouncements();
      await keys(t, [up, left, enter]);
      expect(drawn(t)[1], 'July 2026');
      expect(
        [for (final a in t.takeAnnouncements()) a.message],
        ['August 2026', 'July 2026', 'Sunday, July 12, 2026'],
      );
      await keys(t, [right]);
      expect(marked(t, '<'), '13<');
    });

    testWidgets('from months to years, and no further', (t) async {
      final c = calendar(RawCalendarUnit.month);
      await show(t, c);
      await press(t, '2026');
      await press(t, '2021');
      expect(drawn(t)[1], '2021');
      expect(cells(t), startsWith('Jan Feb'));
      await show(t, calendar(RawCalendarUnit.year));
      expect(
        t.widget<Text>(find.text('2016 – 2027')).key,
        const ValueKey('off'),
      );
    });

    testWidgets('there is none where there is nowhere to go', (t) async {
      await show(
        t,
        calendar(
          RawCalendarUnit.day,
          first: DateTime(2026, 11, 3),
          last: DateTime(2026, 11, 20),
        ),
      );
      expect(
        t.widget<Text>(find.text('November 2026')).key,
        const ValueKey('off'),
      );
    });

    testWidgets('a range by name leads back to the days', (t) async {
      final c = calendar(RawCalendarUnit.day, mode: RawCalendarMode.range);
      await show(t, c, ranges: const [RawNamedDateRange.lastMonth()]);
      await t.tap(find.text('November 2026'));
      await t.pumpAndSettle();
      expect(find.text('Oct'), findsOneWidget);
      await t.tap(find.text('Last month'));
      await t.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
      expect(c.selectedRange!.dayCount, 31);
    });
  });

  group('ranges by name', () {
    testWidgets('say the words of a filter when the app gives none', (t) async {
      const dates = [
        RawFilterDate.today(),
        RawFilterDate.lastDays(7),
        RawFilterDate.lastWeek(),
        RawFilterDate.thisWeek(),
        RawFilterDate.lastMonth(),
        RawFilterDate.thisMonth(),
        RawFilterDate.lastQuarter(),
        RawFilterDate.thisQuarter(),
        RawFilterDate.lastYear(),
        RawFilterDate.thisYear(),
      ];
      Future<List<String>> names(Locale locale) async {
        await show(
          t,
          calendar(RawCalendarUnit.day, mode: RawCalendarMode.range),
          locale: locale,
          width: 5000,
          ranges: [
            const RawNamedDateRange.today(),
            RawNamedDateRange.lastDays(7),
            const RawNamedDateRange.lastWeek(),
            const RawNamedDateRange.thisWeek(),
            const RawNamedDateRange.lastMonth(),
            const RawNamedDateRange.thisMonth(),
            const RawNamedDateRange.lastQuarter(),
            const RawNamedDateRange.thisQuarter(),
            const RawNamedDateRange.lastYear(),
            const RawNamedDateRange.thisYear(),
            const RawNamedDateRange.thisWeek('Mine'),
          ],
        );
        final texts = drawn(t).take(dates.length + 1).toList();
        expect(texts.removeLast(), 'Mine');
        return texts;
      }

      // A filter says them in a sentence, in which some languages have another form.
      const cased = {'de', 'el', 'fil', 'he', 'pl', 'ru', 'uk'};
      for (final locale in RawWidgetsLocalizations.supportedLocales) {
        if (cased.contains(locale.languageCode)) continue;
        final words = RawFilterWords.forLocale(locale);
        // With a capital letter, also a Turkish one.
        expect(await names(locale), [
          for (final date in dates) words.dateTitle(date),
        ], reason: '$locale');
      }
      expect((await names(const Locale('en')))[1], 'Last 7 days');
      expect((await names(const Locale('he')))[4], 'החודש שעבר');
      expect(await names(const Locale('de')), [
        'Heute',
        'Letzte 7 Tage',
        'Letzte Woche',
        'Diese Woche',
        'Letzter Monat',
        'Dieser Monat',
        'Letztes Quartal',
        'Dieses Quartal',
        'Letztes Jahr',
        'Dieses Jahr',
      ]);
      expect((await names(const Locale('pl'))).skip(2), [
        'Zeszły tydzień',
        'Ten tydzień',
        'Zeszły miesiąc',
        'Ten miesiąc',
        'Zeszły kwartał',
        'Ten kwartał',
        'Zeszły rok',
        'Ten rok',
      ]);
      expect((await names(const Locale('ru'))).skip(2), [
        'Прошлая неделя',
        'Эта неделя',
        'Прошлый месяц',
        'Этот месяц',
        'Прошлый квартал',
        'Текущий квартал',
        'Прошлый год',
        'Этот год',
      ]);
      expect((await names(const Locale('uk'))).skip(2), [
        'Минулий тиждень',
        'Цей тиждень',
        'Минулий місяць',
        'Цей місяць',
        'Минулий квартал',
        'Цей квартал',
        'Минулий рік',
        'Цей рік',
      ]);
      expect(
        RawFilterWords.forLocale(const Locale('de'))
            .dateLabel(const RawFilterDate.thisMonth()),
        'diesen Monat',
      );
    });

    testWidgets('over months only those of whole months can be pressed', (
      t,
    ) async {
      final c = calendar(
        RawCalendarUnit.month,
        mode: RawCalendarMode.range,
        last: today,
      );
      await show(
        t,
        c,
        width: 700,
        ranges: [
          RawNamedDateRange.lastDays(7),
          const RawNamedDateRange.thisMonth(),
          const RawNamedDateRange.thisQuarter(),
        ],
      );
      expect(drawn(t).take(3), ['Last 7 days -', 'This month', 'This quarter']);
      await t.tap(find.text('This month'));
      await t.pumpAndSettle();
      // Also while its last days are still to come.
      expect(
        c.selectedRange,
        RawDateRange(DateTime(2026, 11), DateTime(2026, 11, 30)),
      );
      expect(drawn(t)[1], 'This month *');
    });
  });
}
