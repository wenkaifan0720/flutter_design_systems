/// Tests that a finger, Page Up and Page Down turn the month of a design system's calendar.
///
/// ```dart
/// testMonthSwipe(
///   app: (home) => PlannerApp(home: home),
///   calendar: () => PlannerCalendar(
///     value: DateTime(2026, 5, 6),
///     onChanged: (_) {},
///   ),
/// );
/// ```
library;

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawCalendarDatePicker;

/// Tests that a finger's throw over the days shows the next month and back, right to left the other way round, that a
/// short slow pull comes back, and that a mouse pulls nothing. Page Down and Page Up must turn the month too, once Tab has
/// reached the days.
///
/// [app] puts a home page in the design system's app. [calendar] builds a calendar with a month before and after the
/// one it opens on.
void testMonthSwipe({
  required Widget Function(Widget home) app,
  required ValueGetter<Widget> calendar,
}) {
  testWidgets('Page Down and Page Up turn the month', (tester) async {
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(child: calendar()),
        ),
      ),
    );
    await _rest(tester);
    DateTime month() => tester
        .widget<RawCalendarDatePicker>(find.byType(RawCalendarDatePicker))
        .controller
        .month;
    final first = month();
    // The arrows and the month may come before the days.
    for (var i = 0; i < 8 && month() == first; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await _rest(tester);
    }
    expect(
      month(),
      DateTime(first.year, first.month + 1),
      reason: 'Page Down did not turn it.',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await _rest(tester);
    expect(month(), first, reason: 'Page Up did not turn it back.');
  });

  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    testWidgets('a finger turns the month${rtl ? ', right to left' : ''}', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(child: calendar()),
            ),
          ),
        ),
      );
      await _rest(tester);
      final picker = find.byType(RawCalendarDatePicker);
      DateTime month() =>
          tester.widget<RawCalendarDatePicker>(picker).controller.month;
      final first = month();
      DateTime after(int months) => DateTime(first.year, first.month + months);
      // The third week or so: every month has it.
      Offset days() {
        final calendar = tester.getRect(picker);
        return Offset(calendar.center.dx, calendar.top + calendar.height * 0.6);
      }

      final on = Offset(rtl ? 60 : -60, 0);
      await tester.flingFrom(days(), on, 1000);
      await _rest(tester);
      expect(month(), after(1), reason: 'The throw did not turn it.');
      await tester.flingFrom(days(), -on, 1000);
      await _rest(tester);
      expect(month(), first, reason: 'The throw back did not turn it.');
      for (final (kind, way) in [
        (PointerDeviceKind.touch, on),
        (PointerDeviceKind.mouse, on * 3),
      ]) {
        final hand = await tester.startGesture(days(), kind: kind);
        for (var i = 0; i < 10; i++) {
          await hand.moveBy(way / 10);
          await tester.pump(const Duration(milliseconds: 40));
        }
        await tester.pump(const Duration(milliseconds: 200));
        await hand.up();
        await _rest(tester);
        expect(month(), first, reason: 'A slow pull with ${kind.name}.');
        if (kind == PointerDeviceKind.mouse) await hand.removePointer();
      }
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
    });
  }
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}
