// Dates: the calendar, and the field that opens one.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';

import 'app.dart';

void main() {
  useWholePixels();

  final october3 = DateTime(2026, 10, 3);
  final today = DateTime(2026, 11, 20);

  Widget field(
    DateTime? first, {
    DateTime? lastDate,
    bool Function(DateTime day)? selectable,
    double textScale = 1,
    double width = 180,
    bool reduceMotion = false,
  }) => app(
    textScale: textScale,
    reduceMotion: reduceMotion,
    Kept<DateTime?>(
      first,
      width: width,
      (value, change) => MacOsXDateField(
        labelText: 'Due:',
        value: value,
        onChanged: change,
        lastDate: lastDate,
        currentDate: today,
        selectableDayPredicate: selectable,
      ),
    ),
  );
  DateTime? value(WidgetTester tester) => valueOf<DateTime?>(tester);
  Finder button() => find.byType(MacOsXIconButton);
  Finder calendar() => find.byType(MacOsXCalendar);
  Finder day(int number) =>
      find.descendant(of: calendar(), matching: find.text('$number'));

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  Future<void> click(WidgetTester tester, Finder at) async {
    await tester.tap(at, kind: PointerDeviceKind.mouse);
    await settle(tester);
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settle(tester);
  }

  group('with a mouse', () {
    testWidgets('its parts can be typed and stepped', (tester) async {
      await tester.pumpWidget(field(october3));
      await click(tester, find.text('3'));
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(value(tester), DateTime(2026, 10, 4));
      await key(tester, LogicalKeyboardKey.arrowRight);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(value(tester), DateTime(2025, 10, 4));
      // The month keeps the room of two digits.
      final at = tester.getRect(find.text('4'));
      await click(tester, find.text('10'));
      await key(tester, LogicalKeyboardKey.digit9);
      expect(value(tester), DateTime(2025, 9, 4));
      expect(tester.getRect(find.text('4')), at);
    }, variant: desktop);

    testWidgets(
      'the button opens the calendar, and so does Alt with the arrow',
      (tester) async {
        await tester.pumpWidget(field(october3));
        await click(tester, button());
        expect(calendar(), findsOneWidget);
        expect(find.text('October'), findsOneWidget);
        await click(tester, button());
        expect(calendar(), findsNothing);
        await click(tester, find.text('3'));
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
        await settle(tester);
        expect(calendar(), findsOneWidget);
        await key(tester, LogicalKeyboardKey.escape);
        expect(calendar(), findsNothing);
        expect(value(tester), october3);
        // The keyboard is back in the field.
        await key(tester, LogicalKeyboardKey.arrowUp);
        expect(value(tester), isNot(october3));
      },
      variant: desktop,
    );

    testWidgets('a day is chosen with a click, or with the keys', (
      tester,
    ) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      await click(tester, day(21));
      expect(value(tester), DateTime(2026, 10, 21));
      expect(calendar(), findsNothing);
      await click(tester, button());
      await key(tester, LogicalKeyboardKey.arrowDown);
      await key(tester, LogicalKeyboardKey.enter);
      expect(value(tester), DateTime(2026, 10, 28));
    }, variant: desktop);

    testWidgets('the small buttons turn the month and the year', (
      tester,
    ) async {
      await tester.pumpWidget(field(october3, lastDate: DateTime(2027, 2, 9)));
      await click(tester, button());
      await click(tester, find.bySemanticsLabel('Next month'));
      expect(find.text('November'), findsOneWidget);
      await click(tester, find.bySemanticsLabel('2027'));
      expect(find.text('2027'), findsOneWidget);
      expect(value(tester), october3, reason: 'it only looks');
      expect(find.text('February'), findsOneWidget, reason: 'the last month');
      for (final name in ['Next month', '2028']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          isSemantics(hasEnabledState: true, isEnabled: false),
          reason: name,
        );
      }
    }, variant: desktop);

    testWidgets('a day that may not be chosen does nothing', (tester) async {
      await tester.pumpWidget(
        field(october3, selectable: (day) => day.weekday != DateTime.sunday),
      );
      await click(tester, button());
      await click(tester, day(4));
      expect(value(tester), october3);
      expect(calendar(), findsOneWidget);
      await click(tester, day(5));
      expect(value(tester), DateTime(2026, 10, 5));
    }, variant: desktop);

    testWidgets('it does nothing when it is disabled', (tester) async {
      await tester.pumpWidget(
        app(MacOsXDateField(value: october3, onChanged: null)),
      );
      await tester.tap(button(), kind: PointerDeviceKind.mouse);
      await settle(tester);
      expect(calendar(), findsNothing);
    }, variant: desktop);

    testWidgets('a screen reader has every part of it', (tester) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      for (final name in ['Previous month', 'Next month', '2025', '2027']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          isSemantics(isButton: true, hasTapAction: true),
          reason: name,
        );
      }
      final name = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Wednesday, October 21, 2026')),
      );
      name.owner!.performAction(name.id, SemanticsAction.tap);
      await settle(tester);
      expect(value(tester), DateTime(2026, 10, 21));
    }, variant: desktop);

    testWidgets('it has the size of the one in the system', (tester) async {
      await tester.pumpWidget(
        app(
          MacOsXCalendar(
            selectedDate: october3,
            currentDate: today,
            onDateChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(MacOsXCalendar)),
        const Size(121, 56 + 103),
      );
    }, variant: desktop);
  });

  group('with a finger', () {
    testWidgets('the whole field opens the calendar', (tester) async {
      tester.view.physicalSize = const Size(402, 800);
      await tester.pumpWidget(field(october3, width: 200));
      await tester.tap(find.text('Oct 3, 2026'));
      await settle(tester);
      final arrow = find.bySemanticsLabel('Next month');
      expect(tester.getSize(arrow).width, greaterThanOrEqualTo(40));
      await tester.tap(arrow);
      await settle(tester);
      expect(find.text('November 2026'), findsOneWidget);
      expect(value(tester), october3);
      await tester.tap(day(17));
      await settle(tester);
      expect(value(tester), DateTime(2026, 11, 17));
      expect(calendar(), findsNothing);
      expect(find.text('Nov 17, 2026'), findsOneWidget);
    }, variant: phone);

    testWidgets('the calendar stays clear of the edges', (tester) async {
      for (final width in [320.0, 360.0, 402.0]) {
        tester.view.physicalSize = Size(width, 800);
        await tester.pumpWidget(
          page(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                child: MacOsXDateField(value: october3, onChanged: (_) {}),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Oct 3, 2026'));
        await settle(tester);
        final month = tester.getRect(calendar());
        expect(month.left, greaterThanOrEqualTo(8));
        expect(month.right, lessThanOrEqualTo(width - 8));
        expect(tester.takeException(), isNull);
        await tester.tapAt(Offset(width / 2, 790));
        await settle(tester);
        expect(calendar(), findsNothing, reason: '$width');
      }
    }, variant: phone);

    testWidgets('it fades, but not with Reduce Motion', (tester) async {
      for (final reduce in const [false, true]) {
        await tester.pumpWidget(
          field(october3, width: 200, reduceMotion: reduce),
        );
        await tester.tap(find.text('Oct 3, 2026'));
        await settle(tester);
        await tester.tap(day(17));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        expect(calendar(), reduce ? findsNothing : findsOneWidget);
        await settle(tester);
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: phone);
  });

  testWidgets('the height stays from month to month', (tester) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 380,
          child: Align(
            alignment: Alignment.topLeft,
            child: MacOsXCalendar(
              selectedDate: DateTime(2026, 2, 3),
              onDateChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    final heights = <double>{};
    for (var i = 0; i < 12; i++) {
      heights.add(tester.getSize(calendar()).height);
      await tester.tap(find.bySemanticsLabel('Next month'));
      await settle(tester);
    }
    expect(heights, hasLength(1));
  }, variant: both);

  testWidgets('a range is its first and its last day', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<MacOsXDateRange?>(
          MacOsXDateRange(
            start: DateTime(2026, 11, 2),
            end: DateTime(2026, 11, 5),
          ),
          width: 380,
          (value, change) => Align(
            alignment: Alignment.topLeft,
            child: MacOsXCalendar.range(
              selectedRange: value,
              currentDate: today,
              onRangeChanged: change,
            ),
          ),
        ),
      ),
    );
    MacOsXDateRange? range() => valueOf<MacOsXDateRange?>(tester);
    await tester.tap(day(16));
    await settle(tester);
    expect(range()!.start, DateTime(2026, 11, 2), reason: 'half of a range');
    await tester.tap(day(22));
    await settle(tester);
    expect(
      range(),
      MacOsXDateRange(
        start: DateTime(2026, 11, 16),
        end: DateTime(2026, 11, 22),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Next month'));
    await settle(tester);
    expect(range()!.end, DateTime(2026, 11, 22));
  }, variant: both);

  testWidgets('the week begins as in the language, and the year is apart', (
    tester,
  ) async {
    for (final (language, month, first, last) in const [
      ('de', 'Oktober', 'M', 'S'),
      ('ja', '10月', '日', '土'),
    ]) {
      await tester.pumpWidget(
        app(
          locale: Locale(language),
          MacOsXCalendar(
            selectedDate: october3,
            currentDate: today,
            onDateChanged: (_) {},
          ),
        ),
      );
      await tester.pump();
      expect(find.text(month), findsOneWidget, reason: language);
      expect(find.textContaining('2026'), findsOneWidget);
      expect(
        tester.getRect(find.text(first).first).left,
        lessThan(tester.getRect(find.text(last).last).left),
      );
    }
  }, variant: desktop);

  testWidgets('from right to left it is turned round', (tester) async {
    await tester.pumpWidget(
      app(
        Directionality(
          textDirection: TextDirection.rtl,
          child: MacOsXCalendar(
            selectedDate: october3,
            currentDate: today,
            onDateChanged: (_) {},
          ),
        ),
      ),
    );
    expect(
      tester.getCenter(day(5)).dx,
      greaterThan(tester.getCenter(day(6)).dx),
    );
    expect(
      tester.getCenter(find.bySemanticsLabel('Next month')).dx,
      lessThan(tester.getCenter(find.bySemanticsLabel('Previous month')).dx),
    );
  }, variant: both);
}
