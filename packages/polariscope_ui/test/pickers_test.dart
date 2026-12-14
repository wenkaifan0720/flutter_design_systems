import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/item.dart';
import 'package:polariscope_ui/src/material/moulding.dart';

import 'support.dart';

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);
final _today = DateTime(2026, 12, 13);

void main() {
  testWidgets('a colour area keeps saturation rightward right to left', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Center(
          child: SizedBox(
            width: 320,
            child: PolariscopeColorPicker(
              value: const Color(0xFF2F6FDE),
              onChanged: (_) {},
            ),
          ),
        ),
        rtl: true,
      ),
    );
    final across = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((b) => b.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.gradient)
        .whereType<LinearGradient>()
        .firstWhere((g) => g.colors.first == const Color(0xFFFFFFFF));
    // As ui_core places the thumb: white at the left, the pure hue right.
    expect(across.begin, Alignment.centerLeft);
  });

  group('calendars', () {
    testWidgets('a calendar takes a tap and the keys, not a closed day', (
      tester,
    ) async {
      DateTime? chosen;
      await tester.pumpWidget(
        host(
          PolariscopeCalendar(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectedDate: DateTime(2026, 12, 18),
            selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
            autofocus: true,
            onDateChanged: (d) => chosen = d,
          ),
        ),
      );
      expect(find.text('December 2026'), findsOneWidget);
      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();
      expect(chosen, isNull);
      await tester.tap(find.text('22'));
      await tester.pumpAndSettle();
      expect(chosen, DateTime(2026, 12, 22));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(chosen, DateTime(2026, 12, 23));
    });

    testWidgets('a calendar lights its day only while the keys hold the grid', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PolariscopeCalendar(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            selectedDate: DateTime(2026, 12, 18),
            onDateChanged: (_) {},
          ),
        ),
      );
      // The day's own piece of plastic.
      Moulding key() => tester.widget<Moulding>(
        find.descendant(
          of: find.descendant(
            of: find
                .ancestor(of: find.text('18'), matching: find.byType(Stack))
                .first,
            matching: find.byType(MouldedItem),
          ),
          matching: find.byType(Moulding),
        ),
      );
      // The chosen day is the roving day, but nothing holds the focus.
      expect(key().focused, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(key().focused, isTrue);
    });

    testWidgets('a range calendar takes a start and an end', (tester) async {
      PolariscopeDateRange? span;
      await tester.pumpWidget(
        host(
          PolariscopeCalendar.range(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onRangeChanged: (r) => span = r,
          ),
        ),
      );
      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      expect(span, isNull);
      await tester.tap(find.text('12'));
      await tester.pumpAndSettle();
      expect(
        span,
        PolariscopeDateRange(
          start: DateTime(2026, 12, 8),
          end: DateTime(2026, 12, 12),
        ),
      );
    });

    testWidgets('months side by side share one pair of arrows', (tester) async {
      tester.view.physicalSize = const Size(900, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          PolariscopeCalendar.range(
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            months: 2,
            onRangeChanged: (_) {},
          ),
        ),
      );
      expect(find.byType(PolariscopeIconButton), findsNWidgets(2));
      expect(find.text('January 2027'), findsOneWidget);
    });
  });

  group('date pickers', () {
    testWidgets('a date picker opens, chooses and clears', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      DateTime? v = DateTime(2026, 12, 18);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeDatePicker(
                label: 'Due',
                value: v,
                clearable: true,
                firstDate: _first,
                lastDate: _last,
                currentDate: _today,
                onChanged: (d) => set(() => v = d),
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Dec 18, 2026')),
        isSemantics(
          label: 'Due',
          value: 'Friday, December 18, 2026',
          isButton: true,
          hasExpandedState: true,
        ),
      );
      await tester.tap(find.byType(PolariscopeDatePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('22'));
      await tester.pumpAndSettle();
      expect(v, DateTime(2026, 12, 22));
      expect(find.text('December 2026'), findsNothing);
      await tester.tap(find.byType(PolariscopeDatePicker));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Clear'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(v, isNull);
    });

    testWidgets('a range picker takes two days', (tester) async {
      PolariscopeDateRange? v;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: PolariscopeDateRangePicker(
              label: 'Period',
              value: null,
              firstDate: _first,
              lastDate: _last,
              currentDate: _today,
              onChanged: (r) => v = r,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(PolariscopeDateRangePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('8').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('12').first);
      await tester.pumpAndSettle();
      expect(v?.start, DateTime(2026, 12, 8));
      expect(v?.end, DateTime(2026, 12, 12));
    });

    testWidgets('a date and time picker keeps the time with OK', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      DateTime? v = DateTime(2026, 12, 16, 14, 30);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeDateTimePicker(
                label: 'Meeting',
                value: v,
                firstDate: _first,
                lastDate: _last,
                currentDate: _today,
                onChanged: (d) => set(() => v = d),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(PolariscopeDateTimePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('17'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(v, DateTime(2026, 12, 17, 14, 30));
      await tester.tap(find.byType(PolariscopeDateTimePicker));
      await tester.pumpAndSettle();
      await tester.tap(find.text('18'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(v, DateTime(2026, 12, 17, 14, 30));
    });

    testWidgets('a time field steps the segment in focus', (tester) async {
      PolariscopeTimeOfDay? t = const PolariscopeTimeOfDay(hour: 9, minute: 30);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeTimeField(
                label: 'Starts at',
                value: t,
                alwaysUse24HourFormat: true,
                onChanged: (x) => set(() => t = x),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(t, const PolariscopeTimeOfDay(hour: 10, minute: 30));
    });
  });

  group('pickers', () {
    testWidgets('a ruler steps with the arrows', (tester) async {
      var v = 70.0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeRulerPicker(
                value: v,
                min: 30,
                max: 160,
                step: 0.5,
                semanticLabel: 'Weight',
                onChanged: (x) => set(() => v = x),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(v, 70.5);
      expect(find.bySemanticsLabel(RegExp('Weight')), findsOneWidget);
    });

    testWidgets('a dial steps with the arrows', (tester) async {
      var v = 40.0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PolariscopeDialPicker(
              value: v,
              semanticLabel: 'Volume',
              onChanged: (x) => set(() => v = x),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(v, 41);
    });

    testWidgets('a colour picker reports a moved handle', (tester) async {
      var c = const Color(0xFF2F6FDE);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeColorPicker(
                value: c,
                onChanged: (x) => set(() => c = x),
              ),
            ),
          ),
        ),
      );
      expect(find.text('#2F6FDE'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(c, isNot(const Color(0xFF2F6FDE)));
    });

    testWidgets('a wheel turns the column in focus', (tester) async {
      var sel = const [1, 30];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeWheelPicker(
                semanticLabel: 'Duration',
                selection: sel,
                onChanged: (s) => set(() => sel = s),
                columns: [
                  PolariscopeWheelColumn(
                    itemCount: 24,
                    itemLabel: (i) => '$i h',
                    semanticLabel: 'Hours',
                  ),
                  PolariscopeWheelColumn(
                    itemCount: 60,
                    itemLabel: (i) => '$i min',
                    semanticLabel: 'Minutes',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(sel, [2, 30]);
    });

    testWidgets('a wheel\'s lens takes the finger on the down', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: PolariscopeWheelPicker(
              semanticLabel: 'Duration',
              selection: const [1, 30],
              onChanged: (_) {},
              columns: [
                PolariscopeWheelColumn(itemCount: 24, itemLabel: (i) => '$i h'),
                PolariscopeWheelColumn(
                  itemCount: 60,
                  itemLabel: (i) => '$i min',
                ),
              ],
            ),
          ),
        ),
      );
      final lenses = find.descendant(
        of: find.byType(PolariscopeWheelPicker),
        matching: find.byType(Moulding),
      );
      expect(lenses, findsNWidgets(2));
      bool pressed(int i) => tester.widget<Moulding>(lenses.at(i)).pressed!;
      // Down on the hours drum, before the scroll claims the pointer.
      final g = await tester.startGesture(tester.getCenter(find.text('3 h')));
      await tester.pump();
      expect(pressed(0), isTrue);
      expect(pressed(1), isFalse);
      await g.up();
      await tester.pumpAndSettle();
      expect(pressed(0), isFalse);
    });
  });

  for (final (name, scale, rtl, day) in [
    ('200% text', 2.0, false, false),
    ('right to left by day', 1.0, true, true),
  ]) {
    testWidgets('the date and picker parts lay out at $name', (tester) async {
      tester.view.physicalSize = const Size(390, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PolariscopeCalendar(
                  firstDate: _first,
                  lastDate: _last,
                  currentDate: _today,
                  selectedDate: _today,
                  onDateChanged: (_) {},
                ),
                PolariscopeDatePicker(
                  label: 'Due',
                  value: _today,
                  errorText: 'Too late',
                  firstDate: _first,
                  lastDate: _last,
                  onChanged: (_) {},
                ),
                PolariscopeDateRangePicker(
                  label: 'Period',
                  value: PolariscopeDateRange(start: _today, end: _last),
                  firstDate: _first,
                  lastDate: _last,
                  onChanged: (_) {},
                ),
                PolariscopeDateTimePicker(
                  label: 'Meeting',
                  value: DateTime(2026, 12, 16, 14, 30),
                  firstDate: _first,
                  lastDate: _last,
                  onChanged: (_) {},
                ),
                PolariscopeTimeField(
                  label: 'Starts at',
                  value: const PolariscopeTimeOfDay(hour: 9, minute: 30),
                  onChanged: (_) {},
                ),
                PolariscopeDateField(
                  label: 'Born',
                  value: DateTime(1990, 4, 12),
                  onChanged: (_) {},
                ),
                PolariscopeRulerPicker(value: 50, onChanged: (_) {}),
                Center(
                  child: PolariscopeDialPicker(value: 40, onChanged: (_) {}),
                ),
                PolariscopeColorPicker(
                  value: const Color(0xFF2F6FDE),
                  showAlpha: true,
                  onChanged: (_) {},
                ),
                PolariscopeWheelPicker(
                  selection: const [1],
                  onChanged: (_) {},
                  columns: [
                    PolariscopeWheelColumn(
                      itemCount: 24,
                      itemLabel: (i) => '$i hours',
                    ),
                  ],
                ),
              ],
            ),
          ),
          textScale: scale,
          rtl: rtl,
          day: day,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
