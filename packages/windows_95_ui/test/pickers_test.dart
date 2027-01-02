// What the fields that choose something do: dates, a code, labels, a color, and a
// value on a wheel, a ruler and a dial.
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:windows_95_ui/src/parts/calendar_field.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawOtpField;

import 'app.dart';

final DateTime _march14 = DateTime(2027, 3, 14, 9, 30);

Widget _kept<T>(
  T first,
  Widget Function(T value, ValueChanged<T> change) builder, {
  double width = 300,
}) => page(
  Align(
    alignment: Alignment.topCenter,
    child: Kept<T>(first, builder, width: width),
  ),
);

Widget _dateAndTime() => _kept<DateTime?>(
  _march14,
  (value, change) => Win95DatePicker(
    labelText: 'Leaves:',
    value: value,
    currentDate: DateTime(2027, 3, 10),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    showTime: true,
    alwaysUse24HourFormat: true,
    onChanged: change,
  ),
);

// A press on the arrow of the field at the top, which opens it with a mouse.
Future<void> _open(WidgetTester tester, Type field) async {
  final box = tester.getRect(
    find.descendant(
      of: find.byType(field),
      matching: find.byType(Win95CalendarField),
    ),
  );
  await tester.tapAt(
    box.centerRight - const Offset(10, 0),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  group('a date and a time', () {
    testWidgets('are one value, and a new day keeps the time', (tester) async {
      await tester.pumpWidget(_dateAndTime());
      await _open(tester, Win95DatePicker);
      await tester.tap(find.text('18'));
      await tester.pumpAndSettle();
      expect(valueOf<DateTime?>(tester), DateTime(2027, 3, 18, 9, 30));
    }, variant: both);

    testWidgets('are as they were after Escape', (tester) async {
      await tester.pumpWidget(_dateAndTime());
      await _open(tester, Win95DatePicker);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(valueOf<DateTime?>(tester), DateTime(2027, 3, 15, 9, 30));
      await _press(tester, LogicalKeyboardKey.escape);
      expect(find.text('March 2027'), findsNothing);
      expect(valueOf<DateTime?>(tester), _march14);
      final focus = FocusManager.instance.primaryFocus!;
      expect(
        tester.getRect(find.byType(Win95DatePicker)).overlaps(focus.rect),
        isTrue,
      );
    }, variant: desktop);

    testWidgets('can be typed', (tester) async {
      await tester.pumpWidget(_dateAndTime());
      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.digit7);
      expect(valueOf<DateTime?>(tester), DateTime(2027, 7, 14, 9, 30));
    }, variant: desktop);
  });

  group('two dates', () {
    Widget dates() => _kept<Win95DateRange?>(
      Win95DateRange(start: DateTime(2027, 3, 14), end: DateTime(2027, 3, 18)),
      (value, change) => Win95DateRangePicker(
        labelText: 'Away:',
        value: value,
        currentDate: DateTime(2027, 3, 10),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        namedRanges: [RawNamedDateRange.lastDays(7)],
        onChanged: change,
      ),
      width: 340,
    );

    testWidgets('are chosen with a press each', (tester) async {
      await tester.pumpWidget(dates());
      await _open(tester, Win95DateRangePicker);
      await tester.tap(find.text('23'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25'));
      await tester.pumpAndSettle();
      expect(
        valueOf<Win95DateRange?>(tester),
        Win95DateRange(
          start: DateTime(2027, 3, 23),
          end: DateTime(2027, 3, 25),
        ),
      );
    }, variant: both);

    testWidgets('are chosen with one press on their name', (tester) async {
      await tester.pumpWidget(dates());
      await _open(tester, Win95DateRangePicker);
      await tester.tap(find.text('Last 7 days'));
      await tester.pumpAndSettle();
      expect(
        valueOf<Win95DateRange?>(tester),
        Win95DateRange(start: DateTime(2027, 3, 4), end: DateTime(2027, 3, 10)),
      );
    }, variant: both);
  });

  group('a code', () {
    testWidgets('goes from box to box as it is typed', (tester) async {
      String? code;
      await tester.pumpWidget(
        page(
          Center(
            child: Win95OtpField(
              labelText: 'Code:',
              length: 4,
              onCompleted: (value) => code = value,
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(RawOtpField));
      await tester.tapAt(box.centerLeft + const Offset(8, 0));
      await tester.pump();
      tester.testTextInput.enterText('4821');
      await tester.pumpAndSettle();
      expect(code, '4821');
      for (final digit in '4821'.split('')) {
        expect(find.text(digit), findsOneWidget);
      }
    }, variant: both);
  });

  group('labels', () {
    testWidgets('come with a comma or from the list', (tester) async {
      await tester.pumpWidget(
        _kept<List<String>>(
          const ['Garden'],
          (value, change) => Win95TagInput<String>(
            values: value,
            options: const ['Attic', 'Balcony'],
            onCreate: (words) => words,
            onChanged: change,
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Roof,');
      await tester.pumpAndSettle();
      expect(valueOf<List<String>>(tester), ['Garden', 'Roof']);
      await tester.enterText(find.byType(EditableText), 'Bal');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Balcony'));
      await tester.pumpAndSettle();
      expect(valueOf<List<String>>(tester), ['Garden', 'Roof', 'Balcony']);
    }, variant: both);
  });

  group('a color', () {
    Widget picker() => _kept<Color>(
      const Color(0xFF3070C0),
      (value, change) => Win95ColorPicker(value: value, onChanged: change),
    );

    testWidgets('is white in the corner at the start', (tester) async {
      await tester.pumpWidget(picker());
      final box = tester.getRect(find.byType(Win95ColorPicker));
      await tester.tapAt(box.topLeft + const Offset(3, 3));
      await tester.pumpAndSettle();
      final color = valueOf<Color>(tester);
      expect([color.r, color.g, color.b], everyElement(greaterThan(.95)));
    }, variant: both);

    testWidgets('can be typed', (tester) async {
      await tester.pumpWidget(picker());
      await tester.enterText(find.byType(EditableText), '#008000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(valueOf<Color>(tester), const Color(0xFF008000));
    }, variant: both);
  });

  group('a value', () {
    testWidgets('on a wheel goes with the arrow keys', (tester) async {
      await tester.pumpWidget(
        _kept<List<int>>(
          const [4],
          (value, change) => Win95WheelPicker(
            columns: [
              Win95WheelColumn(
                itemCount: 12,
                itemLabel: (index) => 'Room ${index + 1}',
              ),
            ],
            selection: value,
            onChanged: change,
          ),
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(valueOf<List<int>>(tester), [5]);
    }, variant: desktop);

    testWidgets('on a ruler follows the finger', (tester) async {
      await tester.pumpWidget(
        _kept<double>(
          72,
          (value, change) => Win95RulerPicker(value: value, onChanged: change),
        ),
      );
      await tester.drag(
        find.byType(Win95RulerPicker),
        const Offset(60, 0),
        kind: PointerDeviceKind.touch,
      );
      await tester.pumpAndSettle();
      expect(valueOf<double>(tester), inExclusiveRange(40, 72));
    }, variant: both);

    testWidgets('on a dial goes round with the pointer', (tester) async {
      await tester.pumpWidget(
        _kept<double>(
          10,
          (value, change) =>
              Win95DialPicker(value: value, max: 30, onChanged: change),
        ),
      );
      final middle = tester.getCenter(find.byType(Win95DialPicker));
      final hand = await tester.startGesture(
        middle - const Offset(0, 60),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      for (final at in const [Offset(40, -40), Offset(60, 0)]) {
        await hand.moveTo(middle + at);
        await tester.pump();
      }
      await hand.up();
      await tester.pumpAndSettle();
      expect(valueOf<double>(tester), greaterThan(20));
    }, variant: desktop);
  });
}
