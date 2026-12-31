import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// An app often writes selectableDayPredicate in place, which makes it another function each time the app builds. The calendar stays where the
// person has paged it to meanwhile, and the keyboard on its day.
void main() {
  late StateSetter set;
  Widget app(Widget Function(void Function(VoidCallback) set) calendar) =>
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: SizedBox(
            width: 370,
            child: StatefulBuilder(
              builder: (context, setState) {
                set = setState;
                return calendar(setState);
              },
            ),
          ),
        ),
      );
  Future<void> next(WidgetTester t) async {
    await t.tap(find.bySemanticsLabel('Next month'));
    await t.pumpAndSettle();
  }

  testWidgets('a calendar stays on its month as the app builds', (t) async {
    var day = DateTime(2027, 3, 9), last = DateTime(2027, 12, 31);
    await t.pumpWidget(
      app(
        (set) => GlassCalendar(
          value: day,
          firstDate: DateTime(2027),
          lastDate: last,
          selectableDayPredicate: (day) => day.weekday < 6,
          onChanged: (next) => set(() => day = next),
        ),
      ),
    );
    await t.pumpAndSettle();
    await next(t);
    await next(t);
    expect(find.text('May 2027'), findsOne);
    set(() {});
    await t.pumpAndSettle();
    expect(find.text('May 2027'), findsOne);
    // A day the app chooses is shown, and a month past the last day isn't.
    set(() => day = DateTime(2027, 8, 3));
    await t.pumpAndSettle();
    expect(find.text('August 2027'), findsOne);
    await next(t);
    set(() => last = DateTime(2027, 8, 20));
    await t.pumpAndSettle();
    expect(find.text('August 2027'), findsOne);
  });

  testWidgets(
    'a calendar for a stretch of days stays on the last one\'s month',
    (t) async {
      RawDateRange? stay = RawDateRange(DateTime(2027, 3, 29));
      await t.pumpWidget(
        app(
          (set) => GlassCalendar.range(
            range: stay,
            firstDate: DateTime(2027),
            lastDate: DateTime(2027, 12, 31),
            selectableDayPredicate: (day) => day.weekday < 6,
            onRangeChanged: (next) => set(() => stay = next),
          ),
        ),
      );
      await t.pumpAndSettle();
      await next(t);
      await t.tap(find.text('6'));
      await t.pumpAndSettle();
      expect(stay, RawDateRange(DateTime(2027, 3, 29), DateTime(2027, 4, 6)));
      expect(find.text('April 2027'), findsOne);
    },
  );

  testWidgets('the keyboard stays on its day', (t) async {
    var day = DateTime(2027, 3, 9);
    await t.pumpWidget(
      app(
        (set) => GlassCalendar(
          value: day,
          firstDate: DateTime(2027),
          lastDate: DateTime(2027, 12, 31),
          selectableDayPredicate: (day) => day.day != 30,
          onChanged: (next) => set(() => day = next),
        ),
      ),
    );
    await t.pumpAndSettle();
    // The title, the two arrows, the days.
    for (var i = 0; i < 4; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
    }
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    set(() {});
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(day, DateTime(2027, 3, 11));
  });
}
