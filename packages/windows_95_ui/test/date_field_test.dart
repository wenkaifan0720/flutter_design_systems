import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  final october3 = DateTime(2026, 10, 3);
  final today = DateTime(2027, 1, 16);

  Widget field(
    DateTime? first, {
    DateTime? firstDate,
    DateTime? lastDate,
    bool Function(DateTime day)? selectable,
    double textScale = 1,
    double width = 120,
  }) => app(
    textScale: textScale,
    Kept<DateTime?>(
      first,
      width: width,
      (value, change) => Win95DateField(
        labelText: '&Due:',
        value: value,
        onChanged: change,
        firstDate: firstDate,
        lastDate: lastDate,
        currentDate: today,
        selectableDayPredicate: selectable,
      ),
    ),
  );
  DateTime? value(WidgetTester tester) => valueOf<DateTime?>(tester);
  Finder button() => find.bySemanticsLabel('Select date');
  bool isOpen() => find.textContaining('Today: ').evaluate().isNotEmpty;

  Future<TestGesture> press(WidgetTester tester, Offset at) async {
    final mouse = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
    await tester.pump();
    return mouse;
  }

  Future<void> click(WidgetTester tester, Finder at) async {
    final mouse = await press(tester, tester.getCenter(at));
    await mouse.up();
    await tester.pump();
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  // The day of the month shown; the last one in the calendar with that number.
  Finder day(int number) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == 'Win95Month',
    ),
    matching: find.text('$number'),
  );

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

    testWidgets('the calendar opens as the button is pressed', (tester) async {
      await tester.pumpWidget(field(october3));
      final mouse = await press(tester, tester.getCenter(button()));
      expect(isOpen(), isTrue);
      await mouse.up();
      await tester.pump();
      expect(isOpen(), isTrue);
      await click(tester, button());
      expect(isOpen(), isFalse);
      // Alt with the arrow opens it, and so does F4.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
      expect(isOpen(), isTrue);
      await key(tester, LogicalKeyboardKey.escape);
      expect(isOpen(), isFalse);
      await key(tester, LogicalKeyboardKey.f4);
      expect(isOpen(), isTrue);
      expect(value(tester), october3);
    }, variant: desktop);

    testWidgets('the keys move the date at once, and Escape takes it back', (
      tester,
    ) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(value(tester), DateTime(2026, 10, 10));
      await key(tester, LogicalKeyboardKey.pageDown);
      expect(value(tester), DateTime(2026, 11, 10));
      expect(find.text('November'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.home);
      expect(value(tester), DateTime(2026, 11));
      await key(tester, LogicalKeyboardKey.end);
      expect(value(tester), DateTime(2026, 11, 30));
      expect(isOpen(), isTrue);
      await key(tester, LogicalKeyboardKey.escape);
      expect(isOpen(), isFalse);
      expect(value(tester), october3);

      await click(tester, button());
      await key(tester, LogicalKeyboardKey.arrowRight);
      await key(tester, LogicalKeyboardKey.enter);
      expect(isOpen(), isFalse);
      expect(value(tester), DateTime(2026, 10, 4));
      // The keyboard is on the field again.
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(value(tester), isNot(DateTime(2026, 10, 4)));
    }, variant: desktop);

    testWidgets('a day is chosen where the mouse is let go', (tester) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      var mouse = await press(tester, tester.getCenter(day(12)));
      expect(value(tester), october3);
      await mouse.moveTo(tester.getCenter(day(21)));
      await tester.pump();
      // Away from the days nothing is.
      await mouse.moveTo(tester.getCenter(find.text('October')));
      await tester.pump();
      await mouse.up();
      await tester.pump();
      expect(isOpen(), isTrue);
      expect(value(tester), october3);

      mouse = await press(tester, tester.getCenter(day(12)));
      await mouse.moveTo(tester.getCenter(day(21)));
      await mouse.up();
      await tester.pump();
      expect(isOpen(), isFalse);
      expect(value(tester), DateTime(2026, 10, 21));
    }, variant: desktop);

    testWidgets('a grey day is one of the other month', (tester) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      // October begins on a Thursday.
      await click(tester, day(28).first);
      expect(value(tester), DateTime(2026, 9, 28));
    }, variant: desktop);

    testWidgets('a held arrow goes from month to month', (tester) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      final mouse = await press(
        tester,
        tester.getCenter(find.bySemanticsLabel('Next month')),
      );
      expect(value(tester), DateTime(2026, 11, 3));
      await tester.pump(const Duration(milliseconds: 380));
      expect(value(tester), DateTime(2026, 11, 3));
      await tester.pump(const Duration(milliseconds: 10));
      expect(value(tester), DateTime(2026, 12, 3));
      await tester.pump(const Duration(milliseconds: 385));
      expect(value(tester), DateTime(2027, 1, 3));
      await mouse.up();
      await tester.pump(const Duration(seconds: 1));
      expect(value(tester), DateTime(2027, 1, 3));
      expect(isOpen(), isTrue);
    }, variant: desktop);

    testWidgets('the name of the month opens all months where it is pressed', (
      tester,
    ) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      final at = tester.getTopLeft(find.text('October')) + const Offset(9, 5);
      await (await press(tester, at)).up();
      await tester.pumpAndSettle();
      // The first row is 3 pixels below the corner, and its text 24 beside it.
      expect(tester.getTopLeft(find.text('January')) - at, const Offset(24, 4));
      await click(tester, find.text('April'));
      await tester.pumpAndSettle();
      expect(value(tester), DateTime(2026, 4, 3));
      expect(find.text('January'), findsNothing);
      expect(isOpen(), isTrue);
    }, variant: desktop);

    testWidgets('a pressed year has two buttons', (tester) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      final year = find.text('2026').last;
      final at = tester.getRect(year);
      await click(tester, year);
      // Up is over down, a pixel after the year.
      final up = at.centerRight + const Offset(12, -5);
      await (await press(tester, up)).up();
      await tester.pump();
      await (await press(tester, up)).up();
      await tester.pump();
      expect(value(tester), DateTime(2028, 10, 3));
      await (await press(tester, up + const Offset(0, 9))).up();
      await tester.pump();
      expect(value(tester), DateTime(2027, 10, 3));
      // A press elsewhere takes them away.
      await click(tester, find.text('Sun'));
      await (await press(tester, up)).up();
      await tester.pump();
      expect(value(tester), DateTime(2027, 10, 3));
      expect(isOpen(), isTrue);
    }, variant: desktop);

    testWidgets('a press on today chooses it', (tester) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      final mouse = await press(
        tester,
        tester.getCenter(find.text('Today: 1/16/2027')),
      );
      expect(value(tester), today);
      await mouse.up();
      await tester.pump();
      expect(isOpen(), isFalse);
    }, variant: desktop);

    testWidgets('it stays within its limits', (tester) async {
      await tester.pumpWidget(
        field(
          october3,
          firstDate: DateTime(2026, 9, 10),
          lastDate: DateTime(2026, 10, 20),
          selectable: (day) => day.day != 15,
        ),
      );
      await click(tester, button());
      await click(tester, find.bySemanticsLabel('Next month'));
      await click(tester, day(21));
      await click(tester, day(15));
      await click(tester, find.textContaining('Today: '));
      expect(value(tester), october3);
      expect(isOpen(), isTrue);
      await click(tester, find.bySemanticsLabel('Previous month'));
      expect(value(tester), DateTime(2026, 9, 10));
      await click(tester, find.bySemanticsLabel('Previous month'));
      expect(value(tester), DateTime(2026, 9, 10));
    }, variant: desktop);

    testWidgets('without a date the month moves alone', (tester) async {
      await tester.pumpWidget(field(null));
      await click(tester, button());
      await click(tester, find.bySemanticsLabel('Next month'));
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(value(tester), isNull);
      expect(find.text('February'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.enter);
      expect(value(tester), DateTime(2027, 2, 23));
    }, variant: desktop);

    testWidgets('it does nothing when it is disabled', (tester) async {
      await tester.pumpWidget(
        app(Win95DateField(value: october3, onChanged: null)),
      );
      await click(tester, button());
      expect(isOpen(), isFalse);
      expect(
        tester.getSemantics(button()),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
    }, variant: desktop);

    testWidgets('a screen reader has every part of it', (tester) async {
      await tester.pumpWidget(field(october3));
      await click(tester, button());
      for (final name in ['Previous month', 'Next month', 'October', '2026']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(name).last),
          isSemantics(isButton: true, hasTapAction: true),
          reason: name,
        );
      }
      final name = tester.getSemantics(
        find.bySemanticsLabel('Wednesday, October 21, 2026'),
      );
      name.owner!.performAction(name.id, SemanticsAction.tap);
      await tester.pump();
      expect(value(tester), DateTime(2026, 10, 21));
    }, variant: desktop);

    testWidgets('it has room for large text', (tester) async {
      tester.view.physicalSize = const Size(900, 800);
      for (final scale in [1.5, 2.0, 3.0]) {
        await tester.pumpWidget(field(october3, textScale: scale, width: 300));
        await click(tester, button());
        await click(tester, find.text('2026').last);
        expect(tester.takeException(), isNull);
        final month = tester.getRect(find.text('October'));
        final next = tester.getRect(find.bySemanticsLabel('Next month'));
        expect(month.right, lessThan(next.left));
        for (final name in ['Sun', 'Mon', 'Wed', 'Sat']) {
          expect(find.text(name), findsOneWidget);
        }
        expect(
          tester.getRect(find.text('Wed')).right,
          lessThanOrEqualTo(tester.getRect(find.text('Thu')).left),
        );
        await key(tester, LogicalKeyboardKey.escape);
      }
    }, variant: desktop);
  });

  group('with a finger', () {
    testWidgets('the whole field opens the calendar', (tester) async {
      tester.view.physicalSize = const Size(402, 800);
      await tester.pumpWidget(field(october3, width: 180));
      expect(
        tester.getSize(find.byType(Win95DateField)).height,
        greaterThanOrEqualTo(40),
      );
      await tester.tap(find.text('Oct 3, 2026'));
      await tester.pumpAndSettle();
      final arrow = find.bySemanticsLabel('Next month');
      expect(tester.getSize(arrow).width, greaterThanOrEqualTo(40));
      expect(tester.getSize(arrow).height, greaterThanOrEqualTo(40));
      // It only looks at another month.
      await tester.tap(arrow);
      await tester.pump();
      expect(find.text('November'), findsOneWidget);
      expect(value(tester), october3);
      await tester.tap(day(17));
      await tester.pumpAndSettle();
      expect(value(tester), DateTime(2026, 11, 17));
      expect(find.text('November'), findsNothing);
      expect(find.text('Nov 17, 2026'), findsOneWidget);
    }, variant: phone);

    testWidgets('on a low phone the calendar covers the field', (tester) async {
      tester.view
        ..physicalSize = const Size(716, 1120)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Win95App(
          home: Center(
            child: Win95DateField(
              value: october3,
              currentDate: today,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.tap(find.byType(Win95DateField));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final month = tester.getRect(
        find.byWidgetPredicate(
          (widget) => '${widget.runtimeType}' == 'Win95Month',
        ),
      );
      expect(month.top, greaterThanOrEqualTo(0));
      expect(month.bottom, lessThanOrEqualTo(560));
    });

    testWidgets('the calendar stays clear of the edges', (tester) async {
      for (final width in [320.0, 360.0, 402.0]) {
        tester.view.physicalSize = Size(width, 800);
        await tester.pumpWidget(field(october3, width: 180));
        await tester.tap(find.text('Oct 3, 2026'));
        await tester.pumpAndSettle();
        final month = tester.getRect(
          find.byWidgetPredicate(
            (widget) => '${widget.runtimeType}' == 'Win95Month',
          ),
        );
        expect(month.left, greaterThanOrEqualTo(8));
        expect(month.right, lessThanOrEqualTo(width - 8));
        expect(tester.takeException(), isNull);
        await tester.tapAt(Offset(width / 2, 790));
        await tester.pumpAndSettle();
      }
    }, variant: phone);

    testWidgets('the height stays from month to month', (tester) async {
      tester.view.physicalSize = const Size(402, 800);
      await tester.pumpWidget(field(DateTime(2026, 2, 3), width: 180));
      await tester.tap(find.text('Feb 3, 2026'));
      await tester.pumpAndSettle();
      final heights = <double>{};
      for (var i = 0; i < 12; i++) {
        heights.add(
          tester
              .getSize(
                find.byWidgetPredicate(
                  (widget) => '${widget.runtimeType}' == 'Win95Month',
                ),
              )
              .height,
        );
        await tester.tap(find.bySemanticsLabel('Next month'));
        await tester.pump();
      }
      expect(heights, hasLength(1));
    }, variant: phone);
  });

  testWidgets('a range is its first and its last day', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<Win95DateRange?>(
          Win95DateRange(
            start: DateTime(2026, 11, 2),
            end: DateTime(2026, 11, 5),
          ),
          width: 300,
          (value, change) => Align(
            alignment: Alignment.topLeft,
            child: Win95Calendar.range(
              selectedRange: value,
              onRangeChanged: change,
            ),
          ),
        ),
      ),
    );
    Win95DateRange? range() => valueOf<Win95DateRange?>(tester);
    await click(tester, day(16));
    expect(range()!.start, DateTime(2026, 11, 2));
    await click(tester, day(22));
    expect(
      range(),
      Win95DateRange(
        start: DateTime(2026, 11, 16),
        end: DateTime(2026, 11, 22),
      ),
    );
    // The month alone changes, and the keys only move the focus.
    await click(tester, find.bySemanticsLabel('Next month'));
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(range()!.end, DateTime(2026, 11, 22));
    expect(find.text('December'), findsOneWidget);
  }, variant: desktop);

  Widget inLanguage(String language, Widget child) => app(
    Builder(
      builder: (context) => Localizations.override(
        context: context,
        locale: Locale(language),
        delegates: RawWidgetsLocalizations.delegates,
        child: child,
      ),
    ),
  );

  testWidgets('the year and the week are in the order of the language', (
    tester,
  ) async {
    await tester.pumpWidget(
      inLanguage(
        'ja',
        Win95Calendar(
          selectedDate: october3,
          currentDate: today,
          onDateChanged: (_) {},
        ),
      ),
    );
    expect(
      tester.getRect(find.textContaining('2026')).right,
      lessThanOrEqualTo(tester.getRect(find.text('10月')).left),
    );
    await tester.pumpWidget(
      inLanguage(
        'de',
        Win95Calendar(
          selectedDate: october3,
          currentDate: today,
          onDateChanged: (_) {},
        ),
      ),
    );
    expect(find.text('Heute: 16.1.2027'), findsOneWidget);
    expect(
      tester.getRect(find.text('Mo')).left,
      lessThan(tester.getRect(find.text('So')).left),
    );
  }, variant: desktop);

  testWidgets('from right to left it is turned round', (tester) async {
    await tester.pumpWidget(
      inLanguage(
        'ar',
        Win95DateField(value: october3, currentDate: today, onChanged: (_) {}),
      ),
    );
    expect(tester.takeException(), isNull);
    final field = tester.getRect(find.byType(Win95DateField));
    await (await press(tester, field.centerLeft + const Offset(9, 0))).up();
    await tester.pump();
    final month = tester.getRect(
      find.byWidgetPredicate(
        (widget) => '${widget.runtimeType}' == 'Win95Month',
      ),
    );
    // 4 pixels from its start, and the frame.
    expect(field.right - month.right, 5);
  }, variant: desktop);
}
