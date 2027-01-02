// The ruler, the colour picker and the date and time pickers: value and
// onChanged, the keyboard, what a screen reader hears, no input while
// disabled, right to left, and nothing ticking at rest.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawColorArea, RawColorSlider, RawWidgetsLocalizations;

import 'support.dart';

Future<void> _settled(WidgetTester tester) async {
  await tester.pumpAndSettle();
  expect(tester.binding.hasScheduledFrame, isFalse, reason: 'it ticks');
}

Widget _rtl(Widget child) =>
    Directionality(textDirection: TextDirection.rtl, child: child);

void main() {
  setUpAll(streamlineLoadFonts);

  final first = DateTime(2026);
  final last = DateTime(2027, 12, 31);
  final today = DateTime(2026, 11, 20);

  group('ruler', () {
    Widget ruler({bool on = true, bool rtl = false, List<double>? values}) {
      double v = 72;
      final child = StatefulBuilder(
        builder: (context, set) => StreamlineRulerPicker(
          value: v,
          min: 30,
          max: 200,
          autofocus: on,
          semanticLabel: 'Weight',
          format: (v, words) => '${words.formatDecimal(v)} kg',
          onChanged: on
              ? (n) {
                  values?.add(n);
                  set(() => v = n);
                }
              : null,
        ),
      );
      return host(SizedBox(width: 360, child: rtl ? _rtl(child) : child));
    }

    testWidgets('a drag and the arrow keys move its scale', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(ruler(values: values));
      await _settled(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settled(tester);
      expect(values.last, 73);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await _settled(tester);
      expect(values.last, 200);
      expect(find.text('200 kg'), findsNWidgets(2));
      await tester.drag(
        find.byType(StreamlineRulerPicker),
        const Offset(90, 0),
      );
      await _settled(tester);
      expect(values.last, lessThan(200));
    });

    testWidgets('right to left, its scale runs the other way', (tester) async {
      await tester.pumpWidget(ruler(rtl: true));
      await _settled(tester);
      expect(
        tester.getCenter(find.text('80 kg')).dx,
        lessThan(tester.getCenter(find.text('70 kg')).dx),
      );
    });

    testWidgets('a figure shows whole or not at all', (tester) async {
      await tester.pumpWidget(ruler());
      await _settled(tester);
      final glass = tester.getRect(find.byType(StreamlineRulerPicker));
      for (final e in find.textContaining('kg').evaluate()) {
        final r = tester.getRect(find.byElementPredicate((f) => f == e));
        expect(r.left, greaterThanOrEqualTo(glass.left));
        expect(r.right, lessThanOrEqualTo(glass.right));
      }
    });

    testWidgets('a slider to a screen reader; off, it takes no input', (
      tester,
    ) async {
      final values = <double>[];
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(ruler(on: false, values: values));
      await _settled(tester);
      final node = tester.getSemantics(find.bySemanticsLabel('Weight'));
      expect(node.value, '72 kg');
      expect(node.flagsCollection.isSlider, isTrue);
      expect(node.flagsCollection.isEnabled, Tristate.isFalse);
      await tester.drag(
        find.byType(StreamlineRulerPicker),
        const Offset(90, 0),
        warnIfMissed: false,
      );
      await _settled(tester);
      expect(values, isEmpty);
      handle.dispose();
    });
  });

  group('colour picker', () {
    const red = Color(0xFFA6262B), green = Color(0xFF2F6B5E);

    Widget picker({
      Color value = green,
      bool alpha = false,
      bool rtl = false,
      ValueChanged<Color>? onChanged,
    }) {
      var v = value;
      final child = StatefulBuilder(
        builder: (context, set) => StreamlineColorPicker(
          value: v,
          showAlpha: alpha,
          swatches: const [
            StreamlineSwatch(color: red, label: 'Signal red'),
            StreamlineSwatch(color: green, label: 'Coach green'),
          ],
          onChanged: (c) {
            onChanged?.call(c);
            set(() => v = c);
          },
        ),
      );
      return host(SizedBox(width: 320, child: rtl ? _rtl(child) : child));
    }

    testWidgets('a press on the plate and the slot mixes a colour', (
      tester,
    ) async {
      var color = green;
      await tester.pumpWidget(picker(onChanged: (c) => color = c));
      await _settled(tester);
      final plate = tester.getRect(find.byType(RawColorArea));
      await tester.tapAt(plate.topRight + const Offset(-1, 1));
      await _settled(tester);
      final strong = HSVColor.fromColor(color);
      expect(strong.saturation, greaterThan(0.98));
      expect(strong.value, greaterThan(0.98));
      await tester.tapAt(tester.getCenter(find.byType(RawColorSlider)));
      await _settled(tester);
      expect(HSVColor.fromColor(color).hue, closeTo(180, 2));
    });

    testWidgets('the arrow keys move the knob with the focus', (tester) async {
      var color = green;
      await tester.pumpWidget(picker(onChanged: (c) => color = c));
      await _settled(tester);
      final before = HSVColor.fromColor(green);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settled(tester);
      expect(
        HSVColor.fromColor(color).saturation,
        greaterThan(before.saturation),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var i = 0; i < 10; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
      }
      await _settled(tester);
      expect(HSVColor.fromColor(color).hue, greaterThan(before.hue + 5));
    });

    testWidgets('its code follows, with how opaque it is', (tester) async {
      await tester.pumpWidget(
        picker(value: const Color(0xB3C9791A), alpha: true),
      );
      await _settled(tester);
      expect(find.text('#C9791AB3'), findsOneWidget);
      expect(find.byType(RawColorSlider), findsNWidgets(2));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(picker());
      await _settled(tester);
      expect(find.text('#2F6B5E'), findsOneWidget);
    });

    testWidgets('right to left, a slot starts at its right', (tester) async {
      var color = green;
      await tester.pumpWidget(picker(rtl: true, onChanged: (c) => color = c));
      await _settled(tester);
      final slot = tester.getRect(find.byType(RawColorSlider));
      await tester.tapAt(Offset(slot.right - 60, slot.center.dy));
      await _settled(tester);
      expect(HSVColor.fromColor(color).hue, lessThan(90));
    });

    testWidgets('a swatch is chosen, and says so', (tester) async {
      final handle = tester.ensureSemantics();
      var color = green;
      await tester.pumpWidget(picker(onChanged: (c) => color = c));
      await _settled(tester);
      CheckedState checked(String label) => tester
          .getSemantics(find.bySemanticsLabel(label))
          .flagsCollection
          .isChecked;
      expect(checked('Coach green'), CheckedState.isTrue);
      await tester.tap(find.bySemanticsLabel('Signal red'));
      await _settled(tester);
      expect(color, red);
      expect(checked('Signal red'), CheckedState.isTrue);
      expect(checked('Coach green'), CheckedState.isFalse);
      // One stop for the keyboard, after the plate and the slot; its arrow
      // keys choose.
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settled(tester);
      expect(color, green);
      handle.dispose();
    });
  });

  group('date and time pickers', () {
    testWidgets('a date opens on its day; choosing one closes it', (
      tester,
    ) async {
      DateTime? day = DateTime(2026, 11, 12);
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineDatePicker(
              label: 'Departs',
              value: day,
              firstDate: first,
              lastDate: last,
              currentDate: today,
              clearable: true,
              onChanged: (d) => set(() => day = d),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settled(tester);
      expect(find.byType(StreamlineCalendar), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settled(tester);
      expect(day, DateTime(2026, 11, 13));
      expect(find.byType(StreamlineCalendar), findsNothing);

      await tester.tap(find.text('Nov 13, 2026'));
      await _settled(tester);
      await tester.tap(find.byType(StreamlineButton).last);
      await _settled(tester);
      expect(day, isNull);
      expect(find.byType(StreamlineCalendar), findsNothing);
    });

    testWidgets('a span closes on its end', (tester) async {
      StreamlineDateRange? span;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineDateRangePicker(
              label: 'Stay',
              hintText: 'Two days',
              value: span,
              firstDate: first,
              lastDate: last,
              currentDate: today,
              onChanged: (s) => set(() => span = s),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Two days'));
      await _settled(tester);
      await tester.tap(find.text('10').first);
      await _settled(tester);
      expect(span, isNull);
      await tester.tap(find.text('18').first);
      await _settled(tester);
      expect(
        span,
        StreamlineDateRange(
          start: DateTime(2026, 11, 10),
          end: DateTime(2026, 11, 18),
        ),
      );
      expect(find.byType(StreamlineCalendar), findsNothing);
      expect(find.text('Nov 10, 2026 – Nov 18, 2026'), findsOneWidget);
    });

    testWidgets('a time is kept with Enter or OK, dropped with Escape', (
      tester,
    ) async {
      StreamlineTimeOfDay? time = const StreamlineTimeOfDay(
        hour: 10,
        minute: 40,
      );
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineTimePicker(
              label: 'Leaves at',
              value: time,
              minuteStep: 5,
              onChanged: (t) => set(() => time = t),
            ),
          ),
        ),
      );
      Future<void> open() async {
        await tester.tap(find.byType(StreamlineTimePicker));
        await _settled(tester);
        expect(find.byType(StreamlineWheelPicker), findsOneWidget);
      }

      await open();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await _settled(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settled(tester);
      expect(find.byType(StreamlineWheelPicker), findsNothing);
      expect(time, const StreamlineTimeOfDay(hour: 10, minute: 40));

      await open();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await _settled(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settled(tester);
      expect(find.byType(StreamlineWheelPicker), findsNothing);
      expect(time, const StreamlineTimeOfDay(hour: 11, minute: 40));

      await open();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await _settled(tester);
      await tester.tap(find.byType(StreamlineButton).last);
      await _settled(tester);
      expect(time, const StreamlineTimeOfDay(hour: 11, minute: 45));
    });

    testWidgets('the drums stand as the language writes a time', (
      tester,
    ) async {
      Future<List<String>> drums(Locale locale) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          StreamlineApp(
            key: ValueKey(locale),
            locale: locale,
            supportedLocales: [locale],
            home: Center(
              child: StreamlineTimePicker(
                value: const StreamlineTimeOfDay(hour: 0, minute: 5),
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(StreamlineTimePicker));
        await tester.pumpAndSettle();
        final wheel = tester.widget<StreamlineWheelPicker>(
          find.byType(StreamlineWheelPicker),
        );
        handle.dispose();
        return [
          for (final (i, c) in wheel.columns.indexed)
            c.itemLabel(wheel.selection[i]),
        ];
      }

      expect(await drums(const Locale('en')), ['12', '05', 'AM']);
      expect(await drums(const Locale('de')), ['00', '05']);
      expect(await drums(const Locale('ko')), ['오전', '12', '05']);
    });

    testWidgets('a moment is a day and a time, kept with OK', (tester) async {
      DateTime? when;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineDateTimePicker(
              label: 'Boards',
              hintText: 'Day and time',
              value: when,
              firstDate: first,
              lastDate: last,
              currentDate: today,
              onChanged: (d) => set(() => when = d),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Day and time'));
      await _settled(tester);
      await tester.tap(find.text('17').first);
      await _settled(tester);
      expect(when, isNull);
      await tester.tap(find.byType(StreamlineButton).last);
      await _settled(tester);
      expect(when, DateTime(2026, 11, 17, 12));
      expect(find.byType(StreamlineWheelPicker), findsNothing);
    });

    testWidgets('a day and its time are joined as the language does', (
      tester,
    ) async {
      for (final (code, mark) in const [
        ('en', ', '),
        ('ar', '، '),
        ('ja', ' '),
      ]) {
        final locale = Locale(code);
        await tester.pumpWidget(
          StreamlineApp(
            key: ValueKey(code),
            locale: locale,
            supportedLocales: [locale],
            home: StreamlineDateTimePicker(
              value: DateTime(2026, 11, 12, 10, 25),
              firstDate: first,
              lastDate: last,
              onChanged: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final words = RawWidgetsLocalizations.of(
          tester.element(find.byType(StreamlineDateTimePicker)),
        );
        expect(
          find.textContaining(
            '${words.formatMediumDate(DateTime(2026, 11, 12))}$mark',
          ),
          findsOneWidget,
          reason: code,
        );
      }
    });

    testWidgets('on a short screen its keys stay in reach', (tester) async {
      tester.view
        ..physicalSize = const Size(640, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          StreamlineDateTimePicker(
            value: DateTime(2026, 11, 12, 10, 25),
            firstDate: first,
            lastDate: last,
            currentDate: today,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.tap(find.byType(StreamlineDateTimePicker));
      await _settled(tester);
      for (var i = 0; i < 2; i++) {
        final key = find.byType(StreamlineButton).at(i);
        expect(key.hitTestable(), findsOneWidget);
      }
    });

    testWidgets('a date and a time are typed part by part', (tester) async {
      DateTime? born;
      StreamlineTimeOfDay? wake;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamlineDateField(
                  label: 'Born',
                  value: born,
                  onChanged: (d) => set(() => born = d),
                ),
                StreamlineTimeField(
                  label: 'Wake',
                  value: wake,
                  onChanged: (t) => set(() => wake = t),
                ),
              ],
            ),
          ),
        ),
      );
      const digits = [
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit5,
        LogicalKeyboardKey.digit6,
        LogicalKeyboardKey.digit7,
        LogicalKeyboardKey.digit8,
        LogicalKeyboardKey.digit9,
      ];
      Future<void> type(String figures) async {
        for (final f in figures.split('')) {
          await tester.sendKeyEvent(digits[int.parse(f)], character: f);
        }
        await _settled(tester);
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await type('05261934');
      expect(born, DateTime(1934, 5, 26));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await type('0745');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP, character: 'p');
      await _settled(tester);
      expect(wake, const StreamlineTimeOfDay(hour: 19, minute: 45));
    });

    testWidgets('a button says its value; off, it does not open', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          StreamlineDatePicker(
            label: 'Departs',
            value: DateTime(2026, 11, 12),
            firstDate: first,
            lastDate: last,
            currentDate: today,
            onChanged: null,
          ),
        ),
      );
      await _settled(tester);
      expect(
        find.semantics.byPredicate(
          (n) =>
              n.flagsCollection.isButton &&
              n.flagsCollection.isEnabled == Tristate.isFalse &&
              n.value.contains('November 12, 2026'),
        ),
        findsOne,
      );
      await tester.tap(find.byType(StreamlineDatePicker), warnIfMissed: false);
      await _settled(tester);
      expect(find.byType(StreamlineCalendar), findsNothing);
      handle.dispose();
    });
  });

  testWidgets('a typed time reads as a picked one at rest, its parts apart '
      'only while it is typed in', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamlineTimePicker(
                label: 'Starts',
                value: const StreamlineTimeOfDay(hour: 9, minute: 0),
                alwaysUse24HourFormat: true,
                onChanged: (_) {},
              ),
              StreamlineTimeField(
                label: 'Ends',
                value: const StreamlineTimeOfDay(hour: 10, minute: 0),
                alwaysUse24HourFormat: true,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hours = find.text('10');
    double gap() =>
        tester.getRect(find.text(':')).left - tester.getRect(hours).right;
    // 10:00, no spaces, its first figure where the picker's 09:00 starts.
    expect(gap(), 0);
    final rest = tester.getRect(hours).left;
    expect(rest, tester.getRect(find.text('09:00')).left);
    await tester.tap(hours);
    await tester.pumpAndSettle();
    expect(gap(), 4);
    expect(tester.getRect(hours).left, rest);
    // Typing ends: together again.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(gap(), 0);
  });
}
