// The date, range and time dialogs in a window too short for them upright, a
// phone's on its side: the head stands beside the calendar or the dial, as in
// Material's own in landscape, and every day, number and button is in reach.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

const _windows = [
  (Size(740, 360), 1.0, TextDirection.ltr),
  (Size(800, 360), 1.0, TextDirection.rtl),
  (Size(800, 360), 1.3, TextDirection.ltr),
  (Size(915, 412), 1.0, TextDirection.ltr),
  (Size(932, 480), 1.0, TextDirection.ltr),
  (Size(568, 320), 1.0, TextDirection.ltr),
];

// August 2026: six weeks, the 1st a Saturday.
final _day = DateTime(2026, 8, 12);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void _window(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _open(
  WidgetTester tester,
  Future<Object?> Function(BuildContext context) show, {
  TextDirection direction = TextDirection.ltr,
  ValueChanged<Object?>? result,
}) async {
  await tester.pumpWidget(
    ExpressiveApp(
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: Builder(
        builder: (context) => ExpressiveTextButton(
          child: const Text('open'),
          onPressed: () => show(context).then(result ?? (_) {}),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await _settle(tester);
  expect(tester.takeException(), isNull);
}

// Closes the dialog, which then disposes of what it holds.
Future<void> _close(WidgetTester tester) async {
  Navigator.of(tester.element(find.text('Cancel'))).pop();
  await _settle(tester);
}

Future<DateTime?> _date(BuildContext context) => showExpressiveDatePicker(
  context: context,
  initialDate: _day,
  firstDate: DateTime(2025),
  lastDate: DateTime(2028),
);

Future<Object?> _range(BuildContext context) => showExpressiveDateRangePicker(
  context: context,
  initialStart: _day,
  initialEnd: DateTime(2026, 8, 20),
  firstDate: DateTime(2025),
  lastDate: DateTime(2028),
);

Future<Object?> _time(BuildContext context) => showExpressiveTimePicker(
  context: context,
  initialHour: 21,
  initialMinute: 30,
  is24Hour: false,
);

Finder _in(Type type, String text) => find.descendant(
  of: find.byType(type),
  matching: find.byWidgetPredicate(
    (widget) => widget is RichText && widget.text.toPlainText() == text,
  ),
);

// Whether a press on the middle of [finder] lands on it.
bool _inReach(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder);
  final at = box.localToGlobal(box.size.center(Offset.zero));
  return (Offset.zero & tester.view.physicalSize).contains(at) &&
      tester.hitTestOnBinding(at).path.any((entry) => entry.target == box);
}

void _expectInReach(WidgetTester tester, Finder finder) =>
    expect(_inReach(tester, finder), isTrue, reason: '$finder');

// [head] wholly at the start of [body].
void _expectBeside(
  WidgetTester tester,
  Finder head,
  Finder body,
  TextDirection direction,
) {
  final a = tester.getRect(head);
  final b = tester.getRect(body);
  if (direction == TextDirection.ltr) {
    expect(a.right, lessThanOrEqualTo(b.left));
  } else {
    expect(a.left, greaterThanOrEqualTo(b.right));
  }
}

void main() {
  for (final (size, textScale, direction) in _windows) {
    final at =
        '${size.width.toInt()} x ${size.height.toInt()}, '
        '${textScale}x, ${direction.name}';

    testWidgets('the date dialog shows every day: $at', (tester) async {
      _window(tester, size, textScale: textScale);
      await _open(tester, _date, direction: direction);
      final dialog = tester.getRect(find.byType(ExpressiveDatePickerDialog));
      expect(dialog.top, greaterThanOrEqualTo(24));
      expect(dialog.bottom, lessThanOrEqualTo(size.height - 24));
      expect(dialog.width, 496);
      for (var day = 1; day <= 31; day++) {
        _expectInReach(tester, _in(ExpressiveDatePicker, '$day'));
      }
      _expectInReach(tester, find.text('Cancel'));
      _expectInReach(tester, find.text('OK'));
      for (final head in ['Select date', '12 Aug 2026']) {
        _expectBeside(tester, find.text(head), _pages, direction);
      }
    });

    testWidgets('the range dialog reaches every day: $at', (tester) async {
      _window(tester, size, textScale: textScale);
      await _open(tester, _range, direction: direction);
      final list = find.descendant(
        of: find.byType(ExpressiveDateRangePicker),
        matching: find.byType(ListView),
      );
      for (final head in ['Select dates', '12 Aug 2026', '20 Aug 2026']) {
        _expectBeside(tester, find.text(head), list, direction);
      }
      // More than two weeks of the first month at once.
      expect(_inReach(tester, _in(ListView, '9')), isTrue);
      for (var day = 1; day <= 31; day++) {
        final figure = _in(ListView, '$day').first;
        await tester.ensureVisible(figure);
        await tester.pump();
        _expectInReach(tester, figure);
      }
      _expectInReach(tester, find.text('Cancel'));
      _expectInReach(tester, find.text('OK'));
    });

    testWidgets('the time dialog shows the whole dial: $at', (tester) async {
      _window(tester, size, textScale: textScale);
      await _open(tester, _time, direction: direction);
      final dialog = tester.getRect(find.byType(ExpressiveTimePickerDialog));
      expect(dialog.top, greaterThanOrEqualTo(24));
      expect(dialog.bottom, lessThanOrEqualTo(size.height - 24));
      for (var hour = 1; hour <= 12; hour++) {
        expect(
          _in(ExpressiveTimePicker, '$hour')
              .evaluate()
              .map((element) => find.byElementPredicate((e) => e == element))
              .any((figure) => _inReach(tester, figure)),
          isTrue,
          reason: '$hour',
        );
      }
      for (final text in ['09', '30', 'AM', 'PM', 'Cancel', 'OK']) {
        _expectInReach(tester, find.text(text));
      }
      for (final head in ['Select time', '09', '30', 'AM', 'PM']) {
        _expectBeside(
          tester,
          find.text(head),
          _in(ExpressiveTimePicker, '12').first,
          direction,
        );
      }
      await _close(tester);
    });
  }

  testWidgets('a day of the last week is chosen', (tester) async {
    _window(tester, const Size(740, 360));
    Object? chosen;
    await _open(tester, _date, result: (day) => chosen = day);
    await tester.tap(_in(ExpressiveDatePicker, '31'));
    await _settle(tester);
    expect(find.text('31 Aug 2026'), findsOne);
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(chosen, DateTime(2026, 8, 31));
  });

  testWidgets('an hour and a minute are chosen on the smaller dial', (
    tester,
  ) async {
    _window(tester, const Size(740, 360));
    Object? chosen;
    await _open(tester, _time, result: (time) => chosen = time);
    await tester.tap(_in(ExpressiveTimePicker, '4').first);
    await _settle(tester);
    await tester.tap(_in(ExpressiveTimePicker, '45').first);
    await _settle(tester);
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(chosen, (hour: 16, minute: 45));
  });

  testWidgets('with large text the whole dial stands over the buttons', (
    tester,
  ) async {
    _window(tester, const Size(800, 360), textScale: 2);
    await _open(tester, _time);
    final scroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(ExpressiveTimePickerDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scroll.position.maxScrollExtent, 0);
    _expectInReach(tester, _in(ExpressiveTimePicker, '6').first);
    await _close(tester);
  });

  testWidgets('a year is chosen beside the head', (tester) async {
    _window(tester, const Size(740, 360));
    await _open(tester, _date);
    await tester.tap(find.text('August 2026'));
    await _settle(tester);
    _expectInReach(tester, _in(GridView, '2027'));
    await tester.tap(_in(GridView, '2027'));
    await _settle(tester);
    expect(find.text('August 2027'), findsOne);
  });

  testWidgets('turning the phone keeps the month', (tester) async {
    _window(tester, const Size(390, 844));
    await _open(tester, _date);
    await tester.tap(find.bySemanticsLabel('Next month'));
    await _settle(tester);
    expect(find.text('September 2026'), findsOne);
    for (final size in const [Size(844, 390), Size(390, 844)]) {
      tester.view.physicalSize = size;
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('September 2026'), findsOne, reason: '$size');
      _expectInReach(tester, _in(ExpressiveDatePicker, '30'));
    }
  });

  testWidgets('turning the phone keeps a date half typed', (tester) async {
    _window(tester, const Size(390, 844));
    await _open(
      tester,
      (context) => showExpressiveDatePicker(
        context: context,
        initialMode: ExpressiveDatePickerMode.input,
      ),
    );
    await tester.enterText(find.byType(EditableText), '0831');
    await _settle(tester);
    for (final size in const [Size(844, 390), Size(390, 844)]) {
      tester.view.physicalSize = size;
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('08/31'), findsOne, reason: '$size');
    }
  });

  testWidgets('the date typed and the buttons stand over the keyboard', (
    tester,
  ) async {
    _window(tester, const Size(844, 390));
    await _open(
      tester,
      (context) => showExpressiveDatePicker(
        context: context,
        initialDate: _day,
        initialMode: ExpressiveDatePickerMode.input,
      ),
    );
    await tester.tap(find.byType(EditableText));
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await _settle(tester);
    expect(tester.takeException(), isNull);
    for (final finder in [find.byType(EditableText), find.text('OK')]) {
      expect(tester.getRect(finder).bottom, lessThanOrEqualTo(190));
      expect(tester.getRect(finder).top, greaterThanOrEqualTo(0));
    }
  });

  for (final (size, keyboard) in const [
    (Size(844, 390), 200.0),
    (Size(800, 360), 200.0),
    (Size(568, 320), 160.0),
  ]) {
    testWidgets('the time typed and the buttons stand over the keyboard: '
        '${size.width.toInt()} x ${size.height.toInt()}', (tester) async {
      _window(tester, size);
      Object? chosen;
      await _open(
        tester,
        (context) => showExpressiveTimePicker(
          context: context,
          initialHour: 9,
          initialMinute: 30,
          is24Hour: true,
          initialMode: ExpressiveTimePickerMode.input,
        ),
        result: (time) => chosen = time,
      );
      await tester.tap(find.byType(EditableText));
      await _settle(tester);
      final focused = FocusManager.instance.primaryFocus;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(FocusManager.instance.primaryFocus, same(focused));
      for (final finder in [
        find.byType(EditableText),
        find.text('30'),
        find.text('Cancel'),
        find.text('OK'),
      ]) {
        expect(
          tester.getRect(finder).bottom,
          lessThanOrEqualTo(size.height - keyboard),
        );
        _expectInReach(
          tester,
          finder.evaluate().single.widget is EditableText
              ? find.descendant(
                  of: finder,
                  matching: find
                      .byElementPredicate(
                        (element) => element.renderObject is RenderEditable,
                      )
                      .last,
                )
              : finder,
        );
      }
      await tester.enterText(find.byType(EditableText), '17');
      await _settle(tester);
      await tester.tap(find.text('OK'));
      await _settle(tester);
      expect(chosen, (hour: 17, minute: 30));
    });
  }

  testWidgets('the keys walk the head, the calendar, then the buttons', (
    tester,
  ) async {
    _window(tester, const Size(740, 360));
    await _open(tester, _date);
    final centres = <Offset>[];
    for (var i = 0; i < 60; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!;
      if (centres.isNotEmpty && focused.rect.center == centres.first) break;
      centres.add(focused.rect.center);
    }
    final rule = tester.getRect(_pages).left;
    final foot = tester.getRect(_pages).bottom;
    int band(Offset at) => at.dx < rule
        ? 0
        : at.dy < foot
        ? 1
        : 2;
    final bands = centres.map(band).toList();
    expect(bands.toSet(), {0, 1, 2});
    // Once round: each of the three is left once.
    var turns = 0;
    for (var i = 0; i < bands.length; i++) {
      if (bands[i] != bands[(i + 1) % bands.length]) turns++;
    }
    expect(turns, 3, reason: '$bands');
  });

  testWidgets('a tall window keeps them upright', (tester) async {
    _window(tester, const Size(1280, 800));
    await _open(tester, _date);
    expect(tester.getSize(find.byType(ExpressiveDatePickerDialog)).width, 360);
    expect(
      tester.getRect(find.text('12 Aug 2026')).bottom,
      lessThan(tester.getRect(_pages).top),
    );
    await tester.tap(find.text('Cancel'));
    await _settle(tester);
    await _open(tester, _time);
    expect(
      tester.getRect(find.text('09')).bottom,
      lessThan(tester.getRect(_in(ExpressiveTimePicker, '12').first).top),
    );
    await _close(tester);
  });
}

Finder get _pages => find.descendant(
  of: find.byType(ExpressiveDatePicker),
  matching: find.byType(PageView),
);
