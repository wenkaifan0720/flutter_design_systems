// Ranges with a name beside a calendar: "Last 7 days".
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawDateRange _range(String text) {
  final [start, end] = text.split(' ');
  return RawDateRange(DateTime.parse(start), DateTime.parse(end));
}

// Its name, with * while it is chosen, < while it has the focus and - while it
// is disabled.
Widget _button(BuildContext context, RawNamedDateRangeDetails range) =>
    RawButton(
      focusNode: range.focusNode,
      onPressed: range.onPressed,
      semanticLabel: range.label,
      semanticSelected: range.selected,
      excludeSemantics: true,
      builder: (context, states, _) => Text(
        '${range.label}${range.selected ? ' *' : ''}'
        '${states.contains(WidgetState.focused) ? ' <' : ''}'
        '${states.contains(WidgetState.disabled) ? ' -' : ''}',
      ),
    );

void main() {
  // A Wednesday.
  final today = DateTime(2026, 11, 18);

  test('their days', () {
    void expectDays(RawNamedDateRange named, String monday, [String? sunday]) {
      expect(named.rangeOf(today, DateTime.monday), _range(monday));
      expect(named.rangeOf(today, DateTime.sunday), _range(sunday ?? monday));
    }

    expectDays(const RawNamedDateRange.today(), '2026-11-18 2026-11-18');
    expectDays(const RawNamedDateRange.yesterday(), '2026-11-17 2026-11-17');
    expectDays(RawNamedDateRange.lastDays(1), '2026-11-18 2026-11-18');
    expectDays(RawNamedDateRange.lastDays(30), '2026-10-20 2026-11-18');
    expectDays(
      const RawNamedDateRange.thisWeek(),
      '2026-11-16 2026-11-22',
      '2026-11-15 2026-11-21',
    );
    expectDays(
      const RawNamedDateRange.lastWeek(),
      '2026-11-09 2026-11-15',
      '2026-11-08 2026-11-14',
    );
    expectDays(const RawNamedDateRange.thisMonth(), '2026-11-01 2026-11-30');
    expectDays(const RawNamedDateRange.lastMonth(), '2026-10-01 2026-10-31');
    expectDays(const RawNamedDateRange.thisQuarter(), '2026-10-01 2026-12-31');
    expectDays(const RawNamedDateRange.lastQuarter(), '2026-07-01 2026-09-30');
    expectDays(const RawNamedDateRange.thisYear(), '2026-01-01 2026-12-31');
    expectDays(const RawNamedDateRange.lastYear(), '2025-01-01 2025-12-31');
  });

  test('their days over the end of a year and in a leap year', () {
    RawDateRange days(RawNamedDateRange named, String today) =>
        named.rangeOf(DateTime.parse(today), DateTime.monday);
    expect(
      days(const RawNamedDateRange.lastMonth(), '2028-01-31'),
      _range('2027-12-01 2027-12-31'),
    );
    expect(
      days(const RawNamedDateRange.lastMonth(), '2028-03-31'),
      _range('2028-02-01 2028-02-29'),
    );
    expect(
      days(const RawNamedDateRange.lastQuarter(), '2028-02-10'),
      _range('2027-10-01 2027-12-31'),
    );
    expect(
      days(const RawNamedDateRange.thisWeek(), '2028-01-01'),
      _range('2027-12-27 2028-01-02'),
    );
    expect(
      days(RawNamedDateRange.lastDays(7), '2028-01-01'),
      _range('2027-12-26 2028-01-01'),
    );
  });

  group('in a calendar', () {
    late RawCalendarController controller;
    late List<RawDateRange> told;
    final named = [
      const RawNamedDateRange.today('Today'),
      RawNamedDateRange.lastDays(7, 'Last 7 days'),
      const RawNamedDateRange.thisMonth('This month'),
      const RawNamedDateRange.lastYear('Last year'),
      const RawNamedDateRange.lastMonth('Last month'),
    ];

    Future<void> show(
      WidgetTester tester, {
      DateTime? lastDate,
      RawDateRange? selected,
      bool Function(DateTime day)? selectable,
      int months = 1,
      TextDirection textDirection = TextDirection.ltr,
      List<RawNamedDateRange>? ranges,
    }) async {
      told = [];
      controller = RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: lastDate ?? DateTime(2027, 12, 31),
        mode: RawCalendarMode.range,
        selectedRange: selected,
        selectable: selectable,
        currentDate: today,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        harness(
          textDirection: textDirection,
          Row(
            children: [
              RawNamedDateRanges(
                controller: controller,
                months: months,
                onChanged: told.add,
                ranges: ranges ?? named,
                rangeBuilder: _button,
              ),
              Expanded(
                child: RawCalendarDatePicker(
                  controller: controller,
                  months: months,
                  dayBuilder: (_, day, _) => Text('${day.date.day}'),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('a press chooses both ends, turns to them and marks it', (
      tester,
    ) async {
      await show(tester);
      await tester.tap(find.text('Last month'));
      await tester.pump();
      expect(controller.selectedRange, _range('2026-10-01 2026-10-31'));
      expect(told, [_range('2026-10-01 2026-10-31')]);
      expect(controller.month, DateTime(2026, 10));
      expect(find.text('Last month *'), findsOne);
      await tester.tap(find.text('Last 7 days'));
      await tester.pump();
      expect(controller.selectedRange, _range('2026-11-12 2026-11-18'));
      expect(controller.month, DateTime(2026, 11));
      expect(find.text('Last month'), findsOne);
      expect(find.text('Last 7 days *'), findsOne);
      // One end chosen in the grid: none is, and a press here chooses anew.
      controller.select(DateTime(2026, 11, 3));
      await tester.pump();
      expect(find.textContaining('*'), findsNothing);
      await tester.tap(find.text('Today'));
      await tester.pump();
      expect(controller.selectedRange, _range('2026-11-18 2026-11-18'));
    });

    testWidgets('it shows both ends where two months have room for them', (
      tester,
    ) async {
      await show(tester, months: 2);
      expect(controller.month, DateTime(2026, 11));
      await tester.tap(find.text('Last month'));
      await tester.pump();
      expect(controller.month, DateTime(2026, 10));
      controller.selectRange(_range('2026-02-10 2026-03-20'), months: 2);
      expect(controller.month, DateTime(2026, 2));
      controller.selectRange(_range('2026-05-10 2026-09-20'), months: 2);
      expect(controller.month, DateTime(2026, 8));
    });

    testWidgets('two months open on ones with days to choose', (tester) async {
      await show(tester, months: 2, lastDate: today);
      expect(controller.month, DateTime(2026, 10));
      expect(controller.focusedDay, today);
      await tester.tap(find.text('Last 7 days'));
      await tester.pump();
      expect(controller.month, DateTime(2026, 10));
      // One month shows the day's own, and then a second one beside it.
      await show(tester, lastDate: today);
      expect(controller.month, DateTime(2026, 11));
      await tester.pumpWidget(
        harness(
          RawCalendarDatePicker(
            controller: controller,
            months: 2,
            dayBuilder: (_, day, _) => Text('${day.date.day}'),
          ),
        ),
      );
      expect(controller.month, DateTime(2026, 10));
      await show(tester, months: 2);
      expect(controller.month, DateTime(2026, 11));
      // Never before the first day's month.
      await show(tester, months: 14, lastDate: today);
      expect(controller.month, DateTime(2026));
    });

    testWidgets('one with the days chosen in the grid is marked', (
      tester,
    ) async {
      await show(tester, selected: _range('2026-11-12 2026-11-17'));
      expect(find.textContaining('*'), findsNothing);
      controller
        ..select(DateTime(2026, 11, 12))
        ..select(DateTime(2026, 11, 18));
      await tester.pump();
      expect(find.text('Last 7 days *'), findsOne);
    });

    testWidgets('of two with the same days the one pressed is marked', (
      tester,
    ) async {
      await show(
        tester,
        ranges: [
          RawNamedDateRange(
            'Sprint',
            (_, _) => _range('2026-11-16 2026-11-22'),
          ),
          const RawNamedDateRange.thisWeek('This week'),
        ],
      );
      // In a week that starts on Sunday the two differ.
      expect(controller.selectedRange, isNull);
      await show(
        tester,
        selected: _range('2026-11-01 2026-11-30'),
        ranges: [
          const RawNamedDateRange.thisMonth('This month'),
          RawNamedDateRange(
            'Sprint',
            (_, _) => _range('2026-11-01 2026-11-30'),
          ),
        ],
      );
      expect(find.text('This month *'), findsOne);
      await tester.tap(find.text('Sprint'));
      await tester.pump();
      expect(find.text('Sprint *'), findsOne);
      expect(find.text('This month'), findsOne);
    });

    testWidgets('they are cut to the days offered, and disabled where none '
        'is', (tester) async {
      await show(tester, lastDate: today);
      expect(find.text('Last year -'), findsOne);
      await tester.tap(find.text('This month'));
      await tester.pump();
      expect(controller.selectedRange, _range('2026-11-01 2026-11-18'));
      expect(find.text('This month *'), findsOne);
      await tester.tap(find.text('Last year -'));
      await tester.pump();
      expect(controller.selectedRange, _range('2026-11-01 2026-11-18'));
      // An end that can't be chosen.
      await show(tester, selectable: (day) => day.weekday < 6);
      expect(find.text('This month -'), findsOne);
      expect(find.text('Last 7 days'), findsOne);
    });

    for (final direction in TextDirection.values) {
      testWidgets('one tab stop, the arrow keys move and Enter chooses, '
          '${direction.name}', (tester) async {
        await show(
          tester,
          textDirection: direction,
          lastDate: today,
          selected: _range('2026-11-12 2026-11-18'),
        );
        final rtl = direction == TextDirection.rtl;
        Future<void> press(LogicalKeyboardKey key, String focused) async {
          await tester.sendKeyEvent(key);
          await tester.pump();
          expect(find.text('$focused <'), findsOne, reason: key.debugName);
        }

        await press(LogicalKeyboardKey.tab, 'Last 7 days *');
        await press(LogicalKeyboardKey.arrowDown, 'This month');
        // Past the one disabled.
        await press(
          rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
          'Last month',
        );
        await press(LogicalKeyboardKey.home, 'Today');
        await press(LogicalKeyboardKey.end, 'Last month');
        expect(controller.selectedRange, _range('2026-11-12 2026-11-18'));
        await press(LogicalKeyboardKey.enter, 'Last month *');
        expect(controller.selectedRange, _range('2026-10-01 2026-10-31'));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(find.textContaining('<'), findsNothing);
      });
    }

    testWidgets('where the calendar takes none they are disabled', (
      tester,
    ) async {
      await show(tester, selectable: (_) => false);
      await tester.tap(find.text('Today -'));
      await tester.pump();
      expect(controller.selectedRange, isNull);
      expect(told, isEmpty);
    });

    testWidgets('in a row that scrolls the one marked is in sight', (
      tester,
    ) async {
      await show(tester);
      final page = ScrollController();
      addTearDown(page.dispose);
      controller.selectRange(_range('2026-10-01 2026-10-31'));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        harness(
          SingleChildScrollView(
            controller: page,
            child: SizedBox(
              height: 2000,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 300,
                  child: RawNamedDateRanges(
                    controller: controller,
                    ranges: named,
                    rangeBuilder: _button,
                    direction: Axis.horizontal,
                    spacing: 8,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Last month *').hitTestable(), findsOne);
      expect(find.text('Today').hitTestable(), findsNothing);
      // Chosen in the calendar, it comes in; the page round it stays.
      page.jumpTo(5);
      controller.selectRange(_range('2026-11-18 2026-11-18'));
      await tester.pumpAndSettle();
      expect(find.text('Today *').hitTestable(), findsOne);
      expect(page.offset, 5);
      // A mouse has no other way along it.
      await tester.drag(
        find.text('Today *'),
        const Offset(-900, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('Last month').hitTestable(), findsOne);
    });

    testWidgets('a row runs out through the padding round it', (tester) async {
      final calendar = RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: today,
        mode: RawCalendarMode.range,
        currentDate: today,
      );
      addTearDown(calendar.dispose);
      final row = RawNamedDateRanges(
        controller: calendar,
        ranges: named,
        rangeBuilder: _button,
        direction: Axis.horizontal,
      );
      // How far left and right of the row it is cut, 300 wide.
      Future<(double, double)> cut(Widget page) async {
        await tester.pumpWidget(
          harness(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 300, child: page),
            ),
          ),
        );
        final RenderBox box = tester.renderObject(
          find.descendant(
            of: find.byType(RawNamedDateRanges),
            matching: find.byType(ScrollConfiguration),
          ),
        );
        final clip = box.describeApproximatePaintClip(box)!;
        return (clip.left, clip.right - box.size.width);
      }

      const ring = 5.0;
      expect(await cut(row), (-ring, ring));
      expect(
        await cut(Padding(padding: const EdgeInsets.all(20), child: row)),
        (-20, 20),
      );
      // To the card's edge, not on to the page's.
      expect(
        await cut(
          Padding(
            padding: const EdgeInsets.all(30),
            child: Container(
              padding: const EdgeInsets.only(left: 12, right: 8),
              color: const Color(0xFFEEEEEE),
              child: Column(children: [const Text('Period'), row]),
            ),
          ),
        ),
        (-12, 8),
      );
      // Inside the card's frame, whose lines stay whole.
      expect(
        await cut(
          DecoratedBox(
            decoration: BoxDecoration(border: Border.all(width: 3)),
            child: Padding(padding: const EdgeInsets.all(16), child: row),
          ),
        ),
        (-13, 13),
      );
      expect(
        await cut(
          Container(
            padding: const EdgeInsets.all(16),
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                side: const BorderSide(width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: row,
          ),
        ),
        (-16, 16),
      );
      expect(
        await cut(
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [row],
          ),
        ),
        (-24, 24),
      );
      expect(
        await cut(
          RawScrollingBody(
            minChildHeight: 40,
            padding: const EdgeInsets.all(18),
            top: const Text('Period'),
            child: row,
          ),
        ),
        (-18, 18),
      );
      // Beside something it is cut there.
      expect(
        await cut(
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const SizedBox(width: 60),
                Expanded(child: row),
              ],
            ),
          ),
        ),
        (-ring, 20),
      );
    });

    testWidgets('a screen reader hears the name, its days and whether it is '
        'chosen', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, lastDate: today);
      await tester.tap(find.text('Last 7 days'));
      await tester.pump();
      SemanticsData data(String label) =>
          tester.getSemantics(find.textContaining(label)).getSemanticsData();
      final last = data('Last 7 days');
      expect(last.hint, contains('November 12, 2026'));
      expect(last.hint, contains('November 18, 2026'));
      expect(last.flagsCollection.isSelected, Tristate.isTrue);
      expect(last.label, 'Last 7 days');
      expect(last.flagsCollection.isButton, isTrue);
      expect(data('Today').flagsCollection.isSelected, Tristate.isFalse);
      expect('November 18'.allMatches(data('Today').hint), hasLength(1));
      expect(data('Last year').hasAction(SemanticsAction.tap), isFalse);
      expect(find.semantics.byLabel('Select range'), findsOne);
      handle.dispose();
    });
  });
}
