import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// GlassCalendar.multiple against SwiftUI's MultiDatePicker and UICalendarView with several dates (iPhone, iOS 27.2).
void main() {
  const ink = Color(0xFF000000), paper = Color(0xFFFFFFFF);
  late Set<DateTime> days;
  late List<Set<DateTime>> made;
  late StateSetter set;
  setUp(() => made = []);

  DateTime march(int day) => DateTime(2027, 3, day);
  Widget calendar({
    bool off = false,
    bool keeps = false,
    Brightness brightness = Brightness.light,
  }) => GlassApp(
    debugShowCheckedModeBanner: false,
    brightness: brightness,
    home: Center(
      child: SizedBox(
        width: 370,
        child: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return GlassCalendar.multiple(
              days: days,
              firstDate: DateTime(2027),
              lastDate: DateTime(2027, 12, 31),
              currentDate: march(24),
              selectableDayPredicate: (day) => day.day != 30,
              onDaysChanged: off
                  ? null
                  : (next) => setState(() {
                      made.add(next);
                      if (!keeps) days = next;
                    }),
            );
          },
        ),
      ),
    ),
  );

  (Color?, Color?) looks(WidgetTester t, int day) {
    final disc = t.widget<DecoratedBox>(
      find
          .ancestor(of: find.text('$day'), matching: find.byType(DecoratedBox))
          .first,
    );
    return (
      (disc.decoration as ShapeDecoration).color,
      t.widget<Text>(find.text('$day')).style!.color,
    );
  }

  testWidgets('a tap chooses a day more, another on it lets it go', (t) async {
    days = {march(9).add(const Duration(hours: 15)), march(10)};
    await t.pumpWidget(calendar());
    await t.pumpAndSettle();
    expect(find.text('March 2027'), findsOne, reason: 'the first one\'s month');
    await t.tap(find.text('23'));
    await t.pumpAndSettle();
    await t.tap(find.text('9'));
    await t.pumpAndSettle();
    // One that can't be chosen.
    await t.tap(find.text('30'));
    await t.pumpAndSettle();
    expect(made, [
      {march(9), march(10), march(23)},
      {march(10), march(23)},
    ]);
    expect(looks(t, 9), (null, ink));
    expect(looks(t, 23), (ink, paper));
  });

  testWidgets(
    'each has a round disc of the ink, also beside another; today has the accent on its number alone, and none once it is chosen',
    (t) async {
      for (final (brightness, ink, paper, accent) in [
        (Brightness.light, ink, paper, const Color(0xFF0088FF)),
        (Brightness.dark, paper, ink, const Color(0xFF0091FF)),
      ]) {
        days = {march(9), march(10), march(13), march(14)};
        await t.pumpWidget(calendar(brightness: brightness));
        await t.pumpAndSettle();
        for (final day in [9, 10, 13, 14]) {
          expect(looks(t, day), (ink, paper), reason: '$brightness, $day');
        }
        expect(looks(t, 11), (null, ink), reason: '$brightness');
        expect(looks(t, 24), (null, accent), reason: '$brightness');
        expect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Band',
          ),
          findsNothing,
        );
        await t.tap(find.text('24'));
        await t.pumpAndSettle();
        expect(looks(t, 24), (ink, paper), reason: '$brightness, chosen');
      }
    },
  );

  testWidgets('the keys go on from the day they chose', (t) async {
    days = {march(9)};
    await t.pumpWidget(calendar());
    await t.pumpAndSettle();
    await t.tap(find.text('16'));
    await t.pumpAndSettle();
    // The title, the two arrows, the days.
    for (var i = 0; i < 4; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
    }
    for (final key in [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.enter,
    ]) {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }
    expect(made.skip(1), [
      {march(9), march(16), march(17)},
      {march(9), march(16), march(17), march(24)},
      {march(9), march(16), march(17)},
    ]);
  });

  testWidgets('it shows the days the app gives, on the month it is on', (
    t,
  ) async {
    days = {march(9)};
    await t.pumpWidget(calendar(keeps: true));
    await t.pumpAndSettle();
    // The app keeps what it has.
    await t.tap(find.text('16'));
    await t.pumpAndSettle();
    expect(looks(t, 16), (null, ink));
    set(() => days = {DateTime(2027, 5, 4), march(18)});
    await t.pumpAndSettle();
    expect(find.text('March 2027'), findsOne);
    expect(looks(t, 9), (null, ink));
    expect(looks(t, 18), (ink, paper));
    set(() => days = {});
    await t.pumpAndSettle();
    expect(find.text('March 2027'), findsOne);
    expect(looks(t, 18), (null, ink));
  });

  testWidgets('a screen reader hears which are chosen; off, none can be', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    days = {march(9), march(10)};
    await t.pumpWidget(calendar());
    await t.pumpAndSettle();
    Matcher chosen(bool on) =>
        isSemantics(isButton: true, hasSelectedState: true, isSelected: on);
    Finder heard(String day) => find.bySemanticsLabel(RegExp(day));
    expect(t.getSemantics(heard('March 9,')), chosen(true));
    expect(t.getSemantics(heard('March 10,')), chosen(true));
    expect(t.getSemantics(heard('March 11,')), chosen(false));
    await t.pumpWidget(calendar(off: true));
    await t.pumpAndSettle();
    await t.tap(find.text('16'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(made, isEmpty);
    reader.dispose();
  });
}
