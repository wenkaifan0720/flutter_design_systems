// A range of times: chosen in columns, over midnight, and never the same time twice.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  const day = RawTimeRange(
    RawTimeOfDay(hour: 9, minute: 0),
    RawTimeOfDay(hour: 17, minute: 30),
  );
  const night = RawTimeRange(
    RawTimeOfDay(hour: 22, minute: 0),
    RawTimeOfDay(hour: 6, minute: 0),
  );
  final chosen = <RawTimeRange>[];
  setUp(chosen.clear);

  Future<void> show(
    WidgetTester t, {
    RawTimeRange? value,
    bool enabled = true,
    bool use24HourFormat = true,
    String? errorText,
    Locale locale = const Locale('en'),
    double window = 1000,
    double width = 340,
    double textScale = 1,
  }) async {
    t.view
      ..physicalSize = Size(window, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    var now = value;
    await t.pumpWidget(
      MinimalApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: width,
              child: StatefulBuilder(
                builder: (context, update) => MinimalTimeRangePicker(
                  labelText: 'Working hours',
                  value: now,
                  use24HourFormat: use24HourFormat,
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
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> open(WidgetTester t) async {
    await t.tap(find.byType(MinimalPressable).first);
    await t.pumpAndSettle();
  }

  // The [text] in the column at [index]: start hour, start minute, end hour, end
  // minute.
  Future<void> press(WidgetTester t, int index, String text) async {
    final column = find.byType(ListView).at(index);
    await t.tap(find.descendant(of: column, matching: find.text(text)).first);
    await t.pumpAndSettle();
  }

  testWidgets('shows the range and its length', (t) async {
    await show(t, value: day);
    expect(find.text('09:00 – 17:30'), findsOneWidget);
    expect(find.text('8 hr 30 min'), findsOneWidget);
    await show(t, value: night);
    expect(find.text('8 hr · next day'), findsOneWidget);
    await show(t, value: day, use24HourFormat: false);
    expect(find.text('9:00 AM – 5:30 PM'), findsOneWidget);
    await show(t);
    expect(find.text('Choose'), findsOneWidget);
  });

  testWidgets('a choice counts at once in a popover', (t) async {
    await show(t, value: day);
    await open(t);
    await press(t, 2, '18');
    expect(chosen, [
      const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 18, minute: 30),
      ),
    ]);
    // A start that passes the end takes it along.
    await press(t, 2, '16');
    await press(t, 2, '14');
    await press(t, 2, '12');
    await press(t, 2, '10');
    await press(t, 0, '11');
    expect(
      chosen.last,
      const RawTimeRange(
        RawTimeOfDay(hour: 11, minute: 0),
        RawTimeOfDay(hour: 12, minute: 30),
      ),
    );
  });

  testWidgets('nothing is chosen until the first press', (t) async {
    await show(t);
    await open(t);
    expect(chosen, isEmpty);
    await press(t, 0, '08');
    expect(
      chosen.single,
      const RawTimeRange(
        RawTimeOfDay(hour: 8, minute: 0),
        RawTimeOfDay(hour: 17, minute: 0),
      ),
    );
  });

  testWidgets('the same time twice is refused with a line', (t) async {
    await show(
      t,
      value: const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 10, minute: 0),
      ),
    );
    await open(t);
    await press(t, 2, '09');
    expect(find.text('The start and the end are the same'), findsOneWidget);
    expect(chosen, isEmpty);
    await press(t, 2, '08');
    expect(find.text('23 hr · next day'), findsNWidgets(2));
    expect(chosen, hasLength(1));
  });

  testWidgets('on a phone it counts after Done', (t) async {
    await show(t, value: day, window: 390);
    await open(t);
    // One below the other.
    expect(
      t.getTopLeft(find.text('End')).dy,
      greaterThan(t.getBottomLeft(find.byType(ListView).first).dy),
    );
    await press(t, 0, '08');
    expect(chosen, isEmpty);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(chosen.single.start, const RawTimeOfDay(hour: 8, minute: 0));
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('the keyboard opens it and steps through the hours', (t) async {
    await show(t, value: day);
    Future<void> key(LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }

    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.enter);
    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.arrowDown);
    expect(chosen.last.start, const RawTimeOfDay(hour: 10, minute: 0));
    await key(LogicalKeyboardKey.escape);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('a screen reader hears it whole, and which time it sets', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await show(t, value: night);
    expect(
      find.bySemanticsLabel('Working hours, 22:00 – 06:00, 8 hr, next day'),
      findsOneWidget,
    );
    await open(t);
    expect(find.bySemanticsLabel('Start'), findsOneWidget);
    expect(find.bySemanticsLabel('End'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('turned off, and wrong', (t) async {
    await show(t, value: day, enabled: false);
    await t.tap(find.text('09:00 – 17:30'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(ListView), findsNothing);
    await show(t, value: day, errorText: 'Outside our opening hours');
    expect(find.text('Outside our opening hours'), findsOneWidget);
  });

  testWidgets('the length gives way where both have no room', (t) async {
    for (final width in [500.0, 220.0, 150.0]) {
      await show(t, value: night, width: width);
      expect(t.takeException(), isNull);
      final box = t.getRect(find.byType(MinimalPressable));
      final note = t.getRect(find.text('8 hr · next day'));
      expect(note.bottom <= box.bottom, width == 500);
      expect(t.getRect(find.text('22:00 – 06:00')).right, lessThan(box.right));
    }
  });

  testWidgets('it has room with large text, in every language', (t) async {
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      await show(
        t,
        value: night,
        locale: locale,
        window: 390,
        textScale: 2,
        use24HourFormat: false,
      );
      await open(t);
      expect(t.takeException(), isNull, reason: '$locale');
    }
  });
}
