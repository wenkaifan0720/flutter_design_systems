/// Tests for date pickers that take a whole week, month, quarter or year ([testPeriodPickers]), and for a picker of a
/// range of times ([testTimeRangePicker]).
///
/// ```dart
/// testPeriodPickers(
///   app: (child, direction) => PlannerApp(
///     home: child,
///     builder: (context, app) =>
///         Directionality(textDirection: direction, child: app!),
///   ),
///   picker: (tested) => PlannerDatePicker(
///     unit: tested.unit,
///     firstDate: tested.firstDate,
///     lastDate: tested.lastDate,
///     currentDate: tested.currentDate,
///     firstWeekday: tested.firstWeekday,
///     value: tested.value,
///     onChanged: tested.onChanged,
///   ),
///   confirm: 'Done',
/// );
/// ```
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'src/checks.dart';
import 'src/internal/opened.dart';

/// What the tested date picker gets.
typedef PeriodPickerCase = ({
  RawCalendarUnit unit,
  DateTime firstDate,
  DateTime lastDate,
  DateTime currentDate,
  int firstWeekday,
  DateTime? value,
  ValueChanged<DateTime> onChanged,
});

/// What the tested date range picker gets.
typedef PeriodRangePickerCase = ({
  RawCalendarUnit unit,
  DateTime firstDate,
  DateTime lastDate,
  DateTime currentDate,
  int firstWeekday,
  RawDateRange? value,
  ValueChanged<RawDateRange> onChanged,
});

/// What the tested picker of a range of times gets.
typedef TimeRangePickerCase = ({
  RawTimeRange? value,
  bool alwaysUse24HourFormat,
  ValueChanged<RawTimeRange?> onChanged,
});

/// Tests the weeks, months, quarters and years of a [picker] and, if given, of a [rangePicker]: what a press gives, the
/// way over the months to the years, the keyboard, and a phone with large text, also from right to left.
///
/// [app] puts a page in the design system's app. A press on [opener] opens the picker, or else on its last button; the
/// button [confirm] takes what is chosen. Set [isInPage] where the calendar stands in the page, [weekHasEnds] where a
/// week is drawn by its first and its last day and not as one piece, [hasWheels] where a phone has wheels in place of
/// the calendar, and [hasMonthWheels] where a press on the month's name opens wheels.
///
/// Set [hasWiderPages] to false where the month's name doesn't lead to the months and the years, and [opensByTab] to
/// false where the calendar has a key of its own and Tab passes its button, as in Windows. Test those ways yourself.
void testPeriodPickers({
  required Widget Function(Widget child, TextDirection direction) app,
  required Widget Function(PeriodPickerCase tested) picker,
  Widget Function(PeriodRangePickerCase tested)? rangePicker,
  Finder? opener,
  String? confirm,
  bool isInPage = false,
  bool weekHasEnds = false,
  bool hasWheels = false,
  bool hasMonthWheels = false,
  bool hasWiderPages = true,
  bool opensByTab = true,
}) {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size window = _window,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    await _show(tester, app(_page(child), direction), window, textScale);
    if (!isInPage) await _open(tester, opener, direction);
  }

  Widget one(
    RawCalendarUnit unit,
    List<DateTime> told, {
    DateTime? value,
    int firstWeekday = DateTime.monday,
  }) => _Held<DateTime>(
    value: value ?? _today,
    told: told,
    builder: (value, onChanged) => picker((
      unit: unit,
      firstDate: DateTime(2016, 2, 16),
      lastDate: DateTime(2030, 6, 20),
      currentDate: _today,
      firstWeekday: firstWeekday,
      value: value,
      onChanged: onChanged,
    )),
  );

  Widget two(RawCalendarUnit unit, List<RawDateRange> told) =>
      _Held<RawDateRange>(
        value: null,
        told: told,
        builder: (value, onChanged) => rangePicker!((
          unit: unit,
          firstDate: DateTime(2016, 2, 16),
          lastDate: DateTime(2030, 6, 20),
          currentDate: _today,
          firstWeekday: DateTime.monday,
          value: value,
          onChanged: onChanged,
        )),
      );

  for (final MapEntry(key: unit, value: (name, first)) in {
    RawCalendarUnit.week: (_thirdWeek, DateTime(2026, 11, 16)),
    RawCalendarUnit.month: ('September 2026', DateTime(2026, 9)),
    RawCalendarUnit.quarter: ('Q2 2026', DateTime(2026, 4)),
    RawCalendarUnit.year: ('2024', DateTime(2024)),
  }.entries) {
    testWidgets('a ${unit.name} gives its first day once', (tester) async {
      final semantics = tester.ensureSemantics();
      final told = <DateTime>[];
      await show(tester, one(unit, told));
      final open = buttonsOn(tester).length;
      await _press(tester, name);
      await _take(tester, confirm);
      expect(told, [first]);
      if (!isInPage) {
        expect(
          buttonsOn(tester).length,
          lessThan(open),
          reason: 'It is still open.',
        );
      }
      semantics.dispose();
    }, variant: _computers);
  }

  testWidgets('a month with the first day in it can be chosen', (tester) async {
    final semantics = tester.ensureSemantics();
    final told = <DateTime>[];
    await show(
      tester,
      one(RawCalendarUnit.month, told, value: DateTime(2016, 5)),
    );
    await _press(tester, 'February 2016');
    await _take(tester, confirm);
    expect(told, [DateTime(2016, 2)]);
    semantics.dispose();
  }, variant: _computers);

  if (hasWiderPages) {
    testWidgets(
      "the month's name leads to the months and the years",
      skip: hasMonthWheels,
      (tester) async {
        final semantics = tester.ensureSemantics();
        final told = <DateTime>[];
        await show(tester, one(RawCalendarUnit.day, told));
        for (final name in const [
          'November 2026',
          '2026',
          '2024',
          'March 2024',
        ]) {
          await _press(tester, name);
          expect(tester.takeException(), isNull);
          expect(told, isEmpty, reason: 'Only a day is a choice.');
        }
        await _press(tester, 'March 12, 2024');
        await _take(tester, confirm);
        expect(told, [DateTime(2024, 3, 12)]);
        semantics.dispose();
      },
      variant: _computers,
    );
  }

  if (opensByTab) {
    testWidgets('the keyboard chooses a month', (tester) async {
      final semantics = tester.ensureSemantics();
      final told = <DateTime>[];
      await _show(
        tester,
        app(_page(one(RawCalendarUnit.month, told)), TextDirection.ltr),
        _window,
        1,
      );
      if (!isInPage) await openByKey(tester);
      // The calendar is one stop for Tab, and the arrows go through its months.
      bool isInside() {
        final focused = FocusManager.instance.primaryFocus!;
        if (focused is FocusScopeNode) return false;
        return [
          for (final name in const ['October 2026', 'November 2026'])
            _find(tester, name),
        ].every(
          (place) => place != null && focused.rect.contains(place.center),
        );
      }

      for (var tabs = 0; tabs < 12 && !isInside(); tabs++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(isInside(), isTrue, reason: 'Tab never comes to the months.');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await restOf(tester);
      expect(told, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await restOf(tester);
      await _take(tester, confirm);
      expect(told, [DateTime(2026, 10)]);
      semantics.dispose();
    }, variant: _computers);
  }

  testWidgets('a week opens in the month that it begins in', (tester) async {
    final semantics = tester.ensureSemantics();
    // A Sunday: where weeks begin on Monday, its week begins in October.
    await show(
      tester,
      one(
        RawCalendarUnit.week,
        [],
        value: DateTime(2026, 11),
        firstWeekday: DateTime.sunday,
      ),
    );
    // Its name is a button, or the heading where that leads nowhere.
    expect(
      _find(tester, 'November 2026') != null ||
          find.bySemanticsLabel(RegExp('November 2026')).evaluate().isNotEmpty,
      isTrue,
      reason: 'Another month shows.',
    );
    semantics.dispose();
  }, variant: _computers);

  testWidgets('the days of a chosen week have one ink', skip: weekHasEnds, (
    tester,
  ) async {
    await show(
      tester,
      one(RawCalendarUnit.week, [], value: DateTime(2026, 11, 16)),
    );
    final inks = {
      for (var day = 16; day <= 22; day++) '$day': _inkOf(tester, '$day'),
    };
    expect(inks.values.toSet(), hasLength(1), reason: '$inks');
  }, variant: _computers);

  if (rangePicker != null) {
    for (final MapEntry(key: unit, value: (from, to, range)) in {
      RawCalendarUnit.week: (
        'Nov 9, 2026',
        _thirdWeek,
        RawDateRange(DateTime(2026, 11, 9), DateTime(2026, 11, 22)),
      ),
      RawCalendarUnit.month: (
        'February 2026',
        'June 2026',
        RawDateRange(DateTime(2026, 2), DateTime(2026, 6, 30)),
      ),
      RawCalendarUnit.quarter: (
        'Q1 2026',
        'Q2 2026',
        RawDateRange(DateTime(2026), DateTime(2026, 6, 30)),
      ),
      RawCalendarUnit.year: (
        '2024',
        '2026',
        RawDateRange(DateTime(2024), DateTime(2026, 12, 31)),
      ),
    }.entries) {
      testWidgets('a range of ${unit.name}s has whole ones', (tester) async {
        final semantics = tester.ensureSemantics();
        final told = <RawDateRange>[];
        await show(tester, two(unit, told));
        await _press(tester, from);
        await _press(tester, to);
        await _take(tester, confirm);
        expect(told, [range]);
        semantics.dispose();
      }, variant: _computers);
    }
  }

  for (final direction in TextDirection.values) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('weeks, months, quarters and years have room on a phone, '
          '${direction.name}, text ${textScale}x', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final unit in RawCalendarUnit.values) {
          final told = <DateTime>[];
          final ranges = <RawDateRange>[];
          for (final child in [
            one(unit, told),
            if (rangePicker != null) two(unit, ranges),
          ]) {
            final isOne = child is _Held<DateTime>;
            await show(
              tester,
              child,
              window: _phone,
              textScale: textScale,
              direction: direction,
            );
            final name = switch (unit) {
              RawCalendarUnit.day => 'November 16, 2026',
              RawCalendarUnit.week => _thirdWeek,
              RawCalendarUnit.month => 'October 2026',
              RawCalendarUnit.quarter => 'Q3 2026',
              RawCalendarUnit.year => '2025',
            };
            if (!hasWheels || !isOne || unit == RawCalendarUnit.week) {
              await _press(tester, name);
              if (!isOne) await _press(tester, name);
              await _take(tester, confirm);
              expect(
                isOne ? told : ranges,
                hasLength(1),
                reason: 'How often the ${unit.name} came.',
              );
            }
            expect(tester.takeException(), isNull, reason: '$unit');
          }
        }
        semantics.dispose();
      }, variant: _phones);
    }
  }
}

/// Tests a [picker] for a range of times: what it says of a range over midnight, that it opens and closes, and the room
/// on a phone with large text, also from right to left.
///
/// The other parameters are as in [testPeriodPickers]. Leave [opener] null where nothing opens.
void testTimeRangePicker({
  required Widget Function(Widget child, TextDirection direction) app,
  required Widget Function(TimeRangePickerCase tested) picker,
  Finder? opener,
  String? confirm,
  bool opens = true,
}) {
  Widget part(List<RawTimeRange?> told, {RawTimeRange? value, bool? long}) =>
      _Held<RawTimeRange?>(
        value: value,
        told: told,
        builder: (value, onChanged) => picker((
          value: value,
          alwaysUse24HourFormat: long ?? true,
          onChanged: onChanged,
        )),
      );

  testWidgets('a range over midnight says so', (tester) async {
    final semantics = tester.ensureSemantics();
    final told = <RawTimeRange?>[];
    bool saysSo() => timesSaidOn(tester, 'next day') > 0;
    for (final window in const [_window, _phone]) {
      for (final (value, isNight) in const [(_day, false), (_night, true)]) {
        await _show(
          tester,
          app(_page(part(told, value: value)), TextDirection.ltr),
          window,
          1,
        );
        expect(saysSo(), isNight, reason: '$value in $window');
      }
    }
    expect(told, isEmpty);
    semantics.dispose();
  });

  testWidgets('a screen reader hears the name of a range of times once', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final window in const [_window, _phone]) {
      await _show(
        tester,
        app(_page(part([], value: _day)), TextDirection.ltr),
        window,
        1,
      );
      final page = tester.element(find.byType(_Held<RawTimeRange?>));
      const DesignFieldSemanticsCheck(label: 'The field').check(page).verify();
    }
    semantics.dispose();
  });

  for (final direction in TextDirection.values) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets(
        'a range of times has room, ${direction.name}, text ${textScale}x',
        (tester) async {
          final semantics = tester.ensureSemantics();
          for (final window in const [_window, _phone]) {
            for (final long in const [true, false]) {
              final told = <RawTimeRange?>[];
              await _show(
                tester,
                app(_page(part(told, value: _night, long: long)), direction),
                window,
                textScale,
              );
              if (opens) await _open(tester, opener, direction);
              expect(tester.takeException(), isNull);
              await _take(tester, confirm);
              expect(tester.takeException(), isNull);
              expect(told.every((range) => range == _night), isTrue);
            }
          }
          semantics.dispose();
        },
      );
    }
  }
}

const RawTimeRange _day = RawTimeRange(
  RawTimeOfDay(hour: 9, minute: 0),
  RawTimeOfDay(hour: 17, minute: 30),
);
const RawTimeRange _night = RawTimeRange(
  RawTimeOfDay(hour: 22, minute: 0),
  RawTimeOfDay(hour: 6, minute: 30),
);

const Size _window = Size(1100, 900);
const Size _phone = Size(390, 844);
final DateTime _today = DateTime(2026, 11, 12);

// Of the week from 16 November 2026.
const String _thirdWeek = 'Nov 16, 2026';

const TargetPlatformVariant _computers = TargetPlatformVariant({
  TargetPlatform.macOS,
});
const TargetPlatformVariant _phones = TargetPlatformVariant({
  TargetPlatform.android,
});

Widget _page(Widget child) => SingleChildScrollView(
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

Future<void> _show(
  WidgetTester tester,
  Widget app,
  Size window,
  double textScale,
) async {
  tester.view
    ..physicalSize = window
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app));
  await restOf(tester);
  expect(tester.takeException(), isNull);
}

// The colour and the weight of [text].
String _inkOf(WidgetTester tester, String text) {
  final style = tester
      .renderObject<RenderParagraph>(find.text(text, findRichText: true).last)
      .text
      .style;
  return '${style?.color} ${style?.fontWeight} ${style?.fontVariations}';
}

// Opens the picker with [opener], or with the last button on the page.
Future<void> _open(
  WidgetTester tester,
  Finder? opener,
  TextDirection direction,
) async {
  final ltr = direction == TextDirection.ltr;
  await tester.tapAt(
    opener == null
        ? controlsOn(tester)
              .reduce(
                (a, b) =>
                    (ltr ? b.right > a.right + 1 : b.left < a.left - 1) ? b : a,
              )
              .center
        : tester.getCenter(opener),
  );
  await restOf(tester);
  expect(tester.takeException(), isNull);
}

// Where the button called [name] is, or else the last one whose name has it: one
// over the calendar may be the field's own.
Rect? _find(WidgetTester tester, String name) {
  final words = RegExp('(^|\\W)${RegExp.escape(name)}(\\W|\$)');
  Rect? exact, other;
  for (final (label, place) in buttonsOn(tester)) {
    if (label == name) exact = place;
    if (words.hasMatch(label)) other = place;
  }
  return exact ?? other;
}

Future<void> _press(WidgetTester tester, String name) async {
  Rect? place = _find(tester, name);
  expect(place, isNotNull, reason: 'Nothing is called "$name".');
  final found = find.bySemanticsLabel(
    RegExp('(^|\\W)${RegExp.escape(name)}(\\W|\$)'),
  );
  if (found.evaluate().isNotEmpty) {
    await tester.ensureVisible(found.first);
    await restOf(tester);
    place = _find(tester, name);
  }
  await tester.tapAt(place!.center);
  await restOf(tester);
}

// Takes what is chosen where that needs a press of its own.
Future<void> _take(WidgetTester tester, String? confirm) async {
  if (confirm == null) return;
  final button = find.text(confirm);
  if (button.evaluate().isEmpty) return;
  await tester.ensureVisible(button.last);
  await restOf(tester);
  await tester.tap(button.last);
  await restOf(tester);
}

// Holds the value, as an app does, and writes down what it is told.
class _Held<T> extends StatefulWidget {
  const _Held({required this.value, required this.told, required this.builder});

  final T? value;
  final List<T> told;
  final Widget Function(T? value, ValueChanged<T> onChanged) builder;

  @override
  State<_Held<T>> createState() => _HeldState<T>();
}

class _HeldState<T> extends State<_Held<T>> {
  late T? _value = widget.value;

  @override
  Widget build(BuildContext context) => widget.builder(_value, (value) {
    widget.told.add(value);
    setState(() => _value = value);
  });
}
