// A calendar in a dialog fills it, or the dialog is as wide as the calendar: nothing stands at one side with empty room
// beside it. A range shows two months where the window has the room for them, from about 700 wide.
import 'dart:async';

import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

final _first = DateTime(2026), _last = DateTime(2027, 12, 31);

typedef _Open = void Function(BuildContext context);

final _dialogs = <String, _Open>{
  'a range': (context) => unawaited(
    showNeumorphicDateRangePicker(
      context,
      firstDate: _first,
      lastDate: _last,
      initialDateRange: RawDateRange(
        DateTime(2026, 9, 7),
        DateTime(2026, 12, 18),
      ),
    ),
  ),
  'a date': (context) => unawaited(
    showNeumorphicDatePicker(
      context,
      value: DateTime(2026, 9, 7),
      firstDate: _first,
      lastDate: _last,
    ),
  ),
};

Future<void> _raise(
  WidgetTester tester,
  double width,
  _Open open, {
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  late BuildContext page;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    neumorphicApp(
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox.expand();
        },
      ),
      direction: direction,
    ),
  );
  open(page);
  await tester.pumpAndSettle();
}

// A date and a time have no dialog to call up by itself: the key in their field raises it.
Future<void> _raiseDateTime(WidgetTester tester, double width) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    neumorphicApp(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 340,
          child: NeumorphicDateTimePicker(
            labelText: 'Chosen time',
            value: DateTime(2026, 9, 7, 10, 30),
            firstDate: _first,
            lastDate: _last,
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byType(NeumorphicIconButton));
  await tester.pumpAndSettle();
}

// The words over a dialog's month.
final _title = RegExp(
  r'^(Choose (a )?dates?|Chosen time)$',
  caseSensitive: false,
);

// Closes what [_raise] opened, which then disposes of what it holds.
Future<void> _lower(WidgetTester tester) async {
  Navigator.of(tester.element(find.textContaining(_title).last)).pop();
  await tester.pumpAndSettle();
}

// The panel the words and the month stand on, and the month's days from the first column to the last.
(Rect, Rect) _sides(WidgetTester tester) {
  final title = find.textContaining(_title).last;
  final panel = tester.getRect(
    find
        .ancestor(
          of: title,
          matching: find.byWidgetPredicate(
            (w) => '${w.runtimeType}' == 'NeumorphicSurface',
          ),
        )
        .first,
  );
  Rect? days;
  for (final button in find.byType(NeumorphicIconButton).evaluate()) {
    final box = button.renderObject! as RenderBox;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    // A sheet's close key stands with the title.
    if (rect.top < tester.getRect(title).bottom) continue;
    days = days?.expandToInclude(rect) ?? rect;
  }
  return (panel, days!);
}

int _months(WidgetTester tester) =>
    find.textContaining('September 2026').evaluate().length +
    find.textContaining('October 2026').evaluate().length;

void main() {
  setUpAll(() async {
    await loadNeumorphicFonts();
    await loadNeumorphicGlyphs();
  });

  for (final MapEntry(key: name, value: open) in _dialogs.entries) {
    testWidgets("$name stands as far from the dialog's one side as the other", (
      tester,
    ) async {
      for (final width in [
        390.0, 599.0, 600.0, 700.0, 740.0, 800.0, 1024.0, 1440.0, 1920.0, //
      ]) {
        for (final direction in TextDirection.values) {
          await _raise(tester, width, open, direction: direction);
          expect(tester.takeException(), isNull);
          final (panel, days) = _sides(tester);
          expect(
            days.left - panel.left,
            moreOrLessEquals(panel.right - days.right, epsilon: 1),
            reason: '$width $direction: $days in $panel',
          );
          expect(days.left - panel.left, lessThanOrEqualTo(32));
          expect(panel.width, lessThanOrEqualTo(width));
          await _lower(tester);
        }
      }
    });
  }

  testWidgets("a date and a time stand as far from their dialog's sides", (
    tester,
  ) async {
    for (final width in [390.0, 600.0, 800.0, 1440.0]) {
      await _raiseDateTime(tester, width);
      expect(tester.takeException(), isNull);
      final (panel, days) = _sides(tester);
      expect(
        days.left - panel.left,
        moreOrLessEquals(panel.right - days.right, epsilon: 1),
        reason: '$width: $days in $panel',
      );
      expect(days.left - panel.left, lessThanOrEqualTo(32));
    }
  });

  testWidgets('a range shows two months where there is room, else one', (
    tester,
  ) async {
    for (final (width, scale, months) in [
      (390.0, 1.0, 1),
      (640.0, 1.0, 1),
      (760.0, 1.0, 2),
      (1440.0, 1.0, 2),
      (1440.0, 1.3, 2),
    ]) {
      await _raise(tester, width, _dialogs['a range']!, scale: scale);
      expect(_months(tester), months, reason: '$width at $scale');
      await _lower(tester);
    }
  });
}
