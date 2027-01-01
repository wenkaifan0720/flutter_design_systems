// A month, a quarter, a year and a week in the date picker, ranges of them, the way
// from the days to the years, and the numbers of weeks.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCalendarDatePicker;

void main() {
  final today = DateTime(2026, 11, 12);
  final chosen = <DateTime>[];
  final ranges = <RawDateRange>[];
  setUp(() {
    chosen.clear();
    ranges.clear();
  });

  Future<void> show(
    WidgetTester t,
    Widget child, {
    Locale locale = const Locale('en'),
    double width = 1000,
    double textScale = 1,
  }) async {
    t.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      MinimalApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(width: 340, child: child),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Widget picker(
    MinimalDatePickerMode mode, {
    DateTime? value,
    MinimalDatePickerPresentation presentation =
        MinimalDatePickerPresentation.field,
    DateTime? firstDate,
    int? firstWeekday,
    bool? showWeekNumbers,
  }) {
    var now = value;
    return StatefulBuilder(
      builder: (context, update) => MinimalDatePicker(
        labelText: 'Invoice',
        mode: mode,
        presentation: presentation,
        value: now,
        currentDate: today,
        firstDate: firstDate,
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        onChanged: (day) => update(() {
          now = day;
          chosen.add(day);
        }),
      ),
    );
  }

  Widget rangePicker(
    RawCalendarUnit unit, {
    RawDateRange? value,
    List<RawNamedDateRange> namedRanges = const [],
  }) {
    var now = value;
    return StatefulBuilder(
      builder: (context, update) => MinimalDateRangePicker(
        labelText: 'Period',
        unit: unit,
        firstDate: DateTime(2020),
        lastDate: DateTime(2027, 12, 31),
        currentDate: today,
        value: now,
        namedRanges: namedRanges,
        onChanged: (range) => update(() {
          now = range;
          ranges.add(range);
        }),
      ),
    );
  }

  Future<void> press(WidgetTester t, String text) async {
    await t.tap(find.text(text).last);
    await t.pumpAndSettle();
  }

  // The text of the closed field.
  String field(WidgetTester t, Type type) => t
      .widgetList<Text>(
        find.descendant(of: find.byType(type), matching: find.byType(Text)),
      )
      .map((text) => text.data!)
      .last;

  group('a date picker for', () {
    testWidgets('a month gives its first day', (t) async {
      await show(
        t,
        // The first day that can be chosen is in the middle of a month.
        picker(
          MinimalDatePickerMode.month,
          value: today,
          firstDate: DateTime(2026, 9, 16),
        ),
      );
      expect(field(t, MinimalDatePicker), 'November 2026');
      await press(t, 'November 2026');
      expect(find.text('2026'), findsOneWidget);
      await press(t, 'Aug');
      expect(chosen, isEmpty);
      await press(t, 'Sep');
      expect(chosen, [DateTime(2026, 9)]);
      expect(find.text('Sep'), findsNothing, reason: 'it closes');
      expect(field(t, MinimalDatePicker), 'September 2026');
    });

    testWidgets('a quarter and a year', (t) async {
      await show(t, picker(MinimalDatePickerMode.quarter));
      expect(field(t, MinimalDatePicker), 'Choose');
      await press(t, 'Choose');
      await press(t, 'Q3');
      expect(field(t, MinimalDatePicker), 'Q3 2026');
      await show(t, picker(MinimalDatePickerMode.year, value: today));
      await press(t, '2026');
      expect(find.text('2016 – 2027'), findsOneWidget);
      await press(t, '2024');
      expect(chosen, [DateTime(2026, 7), DateTime(2024)]);
    });

    testWidgets('a week, by its days or by its number', (t) async {
      final value = DateTime(2026, 12, 30);
      await show(t, picker(MinimalDatePickerMode.week, value: value));
      expect(field(t, MinimalDatePicker), 'Dec 27, 2026 – Jan 2, 2027');
      await show(
        t,
        picker(
          MinimalDatePickerMode.week,
          value: value,
          firstWeekday: DateTime.monday,
        ),
      );
      expect(field(t, MinimalDatePicker), 'Week 53 of 2026');
      await press(t, 'Week 53 of 2026');
      expect(find.text('53'), findsOneWidget);
      await press(t, '16');
      expect(chosen, [DateTime(2026, 12, 14)]);
      expect(field(t, MinimalDatePicker), 'Week 51 of 2026');
      await show(
        t,
        picker(
          MinimalDatePickerMode.week,
          value: value,
          firstWeekday: DateTime.monday,
          showWeekNumbers: false,
        ),
      );
      expect(field(t, MinimalDatePicker), 'Dec 28, 2026 – Jan 3, 2027');
    });

    testWidgets('a month in a sheet on a phone counts after Done', (t) async {
      await show(t, picker(MinimalDatePickerMode.month), width: 390);
      await press(t, 'Choose');
      await press(t, 'Mar');
      expect(chosen, isEmpty);
      await press(t, 'Done');
      expect(chosen, [DateTime(2026, 3)]);
    });

    testWidgets('a month in a form row, without a time beside it', (t) async {
      await show(
        t,
        picker(
          MinimalDatePickerMode.month,
          value: today,
          presentation: MinimalDatePickerPresentation.compact,
        ),
      );
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.byType(MinimalPressable), findsOneWidget);
      final handle = t.ensureSemantics();
      await t.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp(r'^Invoice\nNovember 2026$')),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('the name of the month', () {
    testWidgets('leads to a date of birth, and back to the days', (t) async {
      await show(t, picker(MinimalDatePickerMode.date, value: today));
      await press(t, 'Nov 12, 2026');
      final size = t.getSize(find.byType(RawCalendarDatePicker));
      await press(t, 'November 2026');
      await press(t, '2026');
      expect(t.getSize(find.byType(RawCalendarDatePicker)), size);
      for (var i = 0; i < 2; i++) {
        await t.tap(find.bySemanticsLabel('Previous page'));
        await t.pumpAndSettle();
      }
      await press(t, '1994');
      await press(t, 'Jul');
      expect(find.text('July 1994'), findsOneWidget);
      expect(chosen, isEmpty);
      await press(t, '20');
      expect(chosen, [DateTime(1994, 7, 20)]);
    });

    testWidgets('works with the keyboard', (t) async {
      await show(
        t,
        picker(
          MinimalDatePickerMode.date,
          value: today,
          presentation: MinimalDatePickerPresentation.inline,
        ),
      );
      Future<void> key(LogicalKeyboardKey key) async {
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
      }

      await key(LogicalKeyboardKey.tab);
      await key(LogicalKeyboardKey.enter);
      expect(find.text('Jan'), findsOneWidget);
      // The months have the focus now.
      await key(LogicalKeyboardKey.arrowUp);
      await key(LogicalKeyboardKey.enter);
      expect(find.text('August 2026'), findsOneWidget);
      await key(LogicalKeyboardKey.arrowRight);
      await key(LogicalKeyboardKey.enter);
      expect(chosen, [DateTime(2026, 8, 13)]);
    });

    testWidgets('over two months leads to two years', (t) async {
      await show(t, rangePicker(RawCalendarUnit.day));
      await press(t, 'Choose');
      await press(t, 'November 2026');
      expect(find.text('2026'), findsOneWidget);
      expect(find.text('2027'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Previous year'));
      await t.pumpAndSettle();
      expect(find.text('2025'), findsOneWidget);
      expect(find.text('Jan'), findsNWidgets(2));
      await press(t, 'Feb');
      expect(find.text('February 2026'), findsOneWidget);
    });
  });

  group('a range of', () {
    testWidgets('months has whole months', (t) async {
      await show(t, rangePicker(RawCalendarUnit.month));
      await press(t, 'Choose');
      // The year before and this one: a period has been.
      expect(find.text('2025'), findsOneWidget);
      await t.tap(find.text('Jan').last);
      await t.pumpAndSettle();
      await t.tap(find.text('Mar').last);
      await t.pumpAndSettle();
      expect(ranges, [RawDateRange(DateTime(2026), DateTime(2026, 3, 31))]);
      expect(field(t, MinimalDateRangePicker), 'January – March 2026');
    });

    testWidgets('months by name, where they are whole', (t) async {
      await show(
        t,
        rangePicker(
          RawCalendarUnit.month,
          namedRanges: [
            RawNamedDateRange.lastDays(7),
            const RawNamedDateRange.lastQuarter(),
          ],
        ),
      );
      await press(t, 'Choose');
      await press(t, 'Last 7 days');
      expect(ranges, isEmpty);
      await press(t, 'Last quarter');
      expect(ranges, [RawDateRange(DateTime(2026, 7), DateTime(2026, 9, 30))]);
    });

    testWidgets('each in the order of its language', (t) async {
      final ninetyDays = RawDateRange(DateTime(2026), DateTime(2026, 3, 31));
      for (final (locale, unit, text) in [
        ('en', RawCalendarUnit.month, 'January – March 2026'),
        ('de', RawCalendarUnit.month, 'Januar – März 2026'),
        ('ja', RawCalendarUnit.month, '2026年1月 – 3月'),
        ('en', RawCalendarUnit.quarter, 'Q1 2026'),
        ('en', RawCalendarUnit.year, '2026'),
        ('en', RawCalendarUnit.week, 'Jan 1 – Mar 31, 2026'),
      ]) {
        await show(
          t,
          rangePicker(unit, value: ninetyDays),
          locale: Locale(locale),
        );
        expect(field(t, MinimalDateRangePicker), text, reason: '$locale $unit');
      }
      await show(
        t,
        rangePicker(
          RawCalendarUnit.quarter,
          value: RawDateRange(DateTime(2025, 10), DateTime(2026, 3, 31)),
        ),
      );
      expect(field(t, MinimalDateRangePicker), 'Q4 2025 – Q1 2026');
    });
  });

  testWidgets('a calendar in the page shows the numbers of its weeks', (
    t,
  ) async {
    await show(
      t,
      MinimalCalendar(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        value: today,
        firstWeekday: DateTime.monday,
        showWeekNumbers: true,
        onChanged: chosen.add,
      ),
    );
    for (final week in ['44', '45', '46', '47', '48', '49']) {
      expect(find.text(week), findsOneWidget);
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('every page has room with large text, in every language', (
    t,
  ) async {
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      for (final unit in RawCalendarUnit.values) {
        await show(
          t,
          SingleChildScrollView(
            child: MinimalCalendar(
              unit: unit,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              value: today,
              showWeekNumbers: true,
              onChanged: chosen.add,
            ),
          ),
          locale: locale,
          textScale: 2,
        );
        expect(t.takeException(), isNull, reason: '$locale $unit');
      }
    }
  });
}
