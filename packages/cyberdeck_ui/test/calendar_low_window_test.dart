// The calendar a date field opens in a low window, a phone's on its side: it
// opens on the side of the field with more room and scrolls there, every day
// and button in reach.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart' show RawDateRange;

const _windows = [
  (Size(740, 360), TextDirection.ltr),
  (Size(740, 360), TextDirection.rtl),
  (Size(915, 412), TextDirection.ltr),
  (Size(800, 480), TextDirection.ltr),
];

// How far the field stands from the top: the room is under it, about even, and
// over it.
const _tops = [16.0, 130.0, 230.0];

final _first = DateTime(2025);
final _last = DateTime(2028);

// August 2026: six weeks, the 1st a Saturday.
final _day = DateTime(2026, 8, 12);

typedef _Field = ({Widget widget, Finder opens});

_Field _date([ValueChanged<DateTime?>? onChanged]) => (
  widget: CyberdeckDatePicker(
    labelText: 'Date',
    value: _day,
    firstDate: _first,
    lastDate: _last,
    onChanged: onChanged ?? (_) {},
  ),
  opens: find.byType(CyberdeckDatePicker),
);

_Field _range() => (
  widget: CyberdeckDateRangePicker(
    labelText: 'Away',
    value: RawDateRange(_day, DateTime(2026, 8, 20)),
    firstDate: _first,
    lastDate: _last,
    onChanged: (_) {},
  ),
  opens: find.byType(CyberdeckDateRangePicker),
);

_Field _dateTime([ValueChanged<DateTime?>? onChanged]) => (
  widget: CyberdeckDateTimePicker(
    labelText: 'Call at',
    value: DateTime(2026, 8, 12, 9, 30),
    firstDate: _first,
    lastDate: _last,
    onChanged: onChanged ?? (_) {},
  ),
  opens: find.byType(CyberdeckIconButton),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _open(
  WidgetTester tester,
  _Field field,
  Size window, {
  double top = 16,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    CyberdeckApp(
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, top, 16, 0),
          child: field.widget,
        ),
      ),
    ),
  );
  await _settle(tester);
  await tester.tap(field.opens);
  await _settle(tester);
  expect(find.byType(CyberdeckCalendar), findsOne);
}

// What scrolls: the date picker's month in its frame, or the date and time
// panel.
Finder get _scroll => find.descendant(
  of: find.byType(SingleChildScrollView),
  matching: find.byType(Scrollable),
);

// Whether a press on the middle of [finder] lands on it.
bool _inReach(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder);
  final at = box.localToGlobal(box.size.center(Offset.zero));
  final view = Offset.zero & (tester.view.physicalSize);
  return view.contains(at) &&
      tester.hitTestOnBinding(at).path.any((entry) => entry.target == box);
}

Future<void> _expectReached(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  expect(_inReach(tester, finder), isTrue, reason: '$finder');
}

Finder _text(String text) => find.descendant(
  of: find.byType(CyberdeckCalendar),
  matching: find.byWidgetPredicate(
    (widget) => widget is RichText && widget.text.toPlainText() == text,
  ),
);

// Whether the days hold the keyboard.
bool _gridFocused() =>
    FocusManager.instance.primaryFocus?.debugLabel == 'RawCalendarDatePicker';

void main() {
  for (final (window, direction) in _windows) {
    for (final top in _tops) {
      final at =
          '${window.width.toInt()} x ${window.height.toInt()}, the field '
          '${top.toInt()} from the top, ${direction.name}';
      for (final (name, field) in [
        ('date', _date()),
        ('range', _range()),
        ('date and time', _dateTime()),
      ]) {
        testWidgets('$name calendar: $at', (tester) async {
          await _open(tester, field, window, top: top, direction: direction);
          expect(tester.takeException(), isNull);

          // All of it on the screen, over or under the field, where there
          // is more room.
          final panel = tester.getRect(_scroll);
          final middle = tester.getCenter(find.byWidget(field.widget)).dy;
          expect(panel.top, greaterThanOrEqualTo(8));
          expect(panel.bottom, lessThanOrEqualTo(window.height - 8));
          if (top == _tops.first) {
            expect(panel.top, greaterThan(middle));
          } else if (top == _tops.last) {
            expect(panel.bottom, lessThan(middle));
          }

          // It opens with the chosen week in view.
          expect(_inReach(tester, _text('12')), isTrue);

          for (var day = 1; day <= 31; day++) {
            final figures = _text('$day');
            for (var i = 0; i < figures.evaluate().length; i++) {
              await _expectReached(tester, figures.at(i));
            }
          }
          if (name == 'date and time') {
            await _expectReached(tester, find.text('CANCEL'));
            await _expectReached(tester, find.text('OK'));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('a day of the last week is chosen, text at 130 %', (
    tester,
  ) async {
    DateTime? chosen;
    await _open(
      tester,
      _date((day) => chosen = day),
      const Size(740, 360),
      top: 130,
      textScale: 1.3,
    );
    await _expectReached(tester, _text('31').last);
    await tester.tap(_text('31').last);
    await _settle(tester);
    expect(chosen, DateTime(2026, 8, 31));
    expect(find.byType(CyberdeckCalendar), findsNothing);
  });

  testWidgets('a date and a time are set', (tester) async {
    DateTime? chosen;
    await _open(
      tester,
      _dateTime((when) => chosen = when),
      const Size(740, 360),
      top: 130,
    );
    await _expectReached(tester, _text('25'));
    await tester.tap(_text('25'));
    await _settle(tester);
    await _expectReached(tester, find.text('OK'));
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(chosen, DateTime(2026, 8, 25, 9, 30));
    expect(find.byType(CyberdeckCalendar), findsNothing);
  });

  testWidgets('the arrow keys bring the day they reach into view', (
    tester,
  ) async {
    DateTime? chosen;
    await _open(
      tester,
      _date((day) => chosen = day),
      const Size(740, 360),
      top: 130,
    );
    for (var i = 0; i < 12 && !_gridFocused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settle(tester);
    }
    expect(_gridFocused(), isTrue);
    for (final day in ['19', '26']) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await _settle(tester);
      expect(_inReach(tester, _text(day).last), isTrue, reason: day);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _settle(tester);
    expect(chosen, DateTime(2026, 8, 26));
  });

  testWidgets('with no day chosen it opens at today', (tester) async {
    await _open(
      tester,
      (
        widget: CyberdeckDateTimePicker(
          labelText: 'Call at',
          value: null,
          firstDate: _first,
          lastDate: _last,
          currentDate: DateTime(2026, 8, 19),
          onChanged: (_) {},
        ),
        opens: find.byType(CyberdeckIconButton),
      ),
      const Size(740, 360),
      top: 130,
    );
    expect(_inReach(tester, _text('19')), isTrue);
  });

  testWidgets('a month turned to stays where the scroll was', (tester) async {
    await _open(tester, _date(), const Size(740, 360), top: 130);
    final position = tester.state<ScrollableState>(_scroll).position;
    position.jumpTo(0);
    await tester.pump();
    for (final turn in ['Next month', 'Previous month']) {
      await tester.tap(find.bySemanticsLabel(turn));
      await _settle(tester);
      expect(position.pixels, 0, reason: turn);
    }
    expect(_text('12'), findsOne);
  });

  testWidgets('with room for the month nothing scrolls', (tester) async {
    await _open(tester, _date(), const Size(390, 844), top: 100);
    final position = tester.state<ScrollableState>(_scroll).position;
    expect(position.maxScrollExtent, 0);
  });
}
