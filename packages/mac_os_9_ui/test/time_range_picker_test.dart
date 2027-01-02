// A range of times: typed, stepped, over midnight, and never the same time twice.
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/period_pickers.dart';

import 'app.dart';

void main() {
  const day = RawTimeRange(
    RawTimeOfDay(hour: 9, minute: 0),
    RawTimeOfDay(hour: 17, minute: 30),
  );
  const night = RawTimeRange(
    RawTimeOfDay(hour: 22, minute: 0),
    RawTimeOfDay(hour: 6, minute: 0),
  );
  final chosen = <RawTimeRange?>[];
  setUp(chosen.clear);

  Future<void> show(
    WidgetTester t, {
    RawTimeRange? value,
    bool enabled = true,
    String? errorText,
  }) async {
    var now = value;
    await t.pumpWidget(
      app(
        key: UniqueKey(),
        StatefulBuilder(
          builder: (context, update) => MacOs9TimeRangePicker(
            labelText: 'Working hours:',
            value: now,
            alwaysUse24HourFormat: true,
            errorText: errorText,
            onChanged: enabled
                ? (range) => update(() {
                    now = range;
                    chosen.add(range);
                  })
                : null,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Tab goes over the minutes of the start to the hours of the end.
  Future<void> toEnd(WidgetTester t) async {
    for (var i = 0; i < 2; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
    }
  }

  testTimeRangePicker(
    app: (child, direction) => MacOs9App(
      home: child,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
    ),
    picker: (tested) => MacOs9TimeRangePicker(
      value: tested.value,
      alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
      onChanged: tested.onChanged,
    ),
    opens: false,
  );

  testWidgets('says how long it is', (t) async {
    await show(t, value: day);
    expect(find.text('8 hr 30 min'), findsOne);
    await show(t, value: night);
    expect(find.text('8 hr · next day'), findsOne);
  }, variant: both);

  testWidgets('the buttons change the part that had the focus, of the start or '
      'of the end', (t) async {
    await show(t, value: day);
    final up = find.byType(MacOs9TimeRangePicker);
    final box = t.getRect(up);
    Future<void> press({required bool more}) async {
      final buttons = find.byWidgetPredicate(
        (w) => '${w.runtimeType}' == 'MacOs9ArrowFace',
      );
      final pair =
          [
            for (final e in buttons.evaluate())
              t.getCenter(find.byWidget(e.widget)),
          ]..sort(
            (a, b) => a.dy.compareTo(b.dy) == 0
                ? b.dx.compareTo(a.dx)
                : a.dy.compareTo(b.dy),
          );
      await t.tapAt(pair[more ? 0 : 1], kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
    }

    expect(box.width, greaterThan(100));
    await press(more: true);
    expect(chosen.last?.start, const RawTimeOfDay(hour: 10, minute: 0));
    await toEnd(t);
    await press(more: false);
    expect(
      chosen.last,
      const RawTimeRange(
        RawTimeOfDay(hour: 10, minute: 0),
        RawTimeOfDay(hour: 16, minute: 30),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    await press(more: true);
    expect(chosen.last?.end, const RawTimeOfDay(hour: 16, minute: 31));
  }, variant: desktop);

  testWidgets('a start that passes the end takes it along', (t) async {
    await show(
      t,
      value: const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 10, minute: 30),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    for (final key in [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2]) {
      await t.sendKeyEvent(key, character: key.keyLabel);
      await t.pumpAndSettle();
    }
    // On to the end: what was typed before counts then.
    await toEnd(t);
    expect(chosen.last?.start, const RawTimeOfDay(hour: 12, minute: 0));
    expect(chosen.last?.duration, const Duration(hours: 1, minutes: 30));
  }, variant: desktop);

  testWidgets('the same time twice is refused with a line', (t) async {
    await show(
      t,
      value: const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 10, minute: 0),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await toEnd(t);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(find.text('The start and the end are the same'), findsOne);
    expect(chosen.nonNulls, isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(find.text('23 hr · next day'), findsOne);
  }, variant: desktop);

  testWidgets('turned off, and wrong', (t) async {
    await show(t, value: day, enabled: false);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pumpAndSettle();
    expect(chosen, isEmpty);
    await show(t, value: day, errorText: 'Outside our opening hours');
    expect(find.text('Outside our opening hours'), findsOne);
  }, variant: desktop);
}
