// A range of dates stands as USWDS's range stands its two date pickers:
// From over To, each well as wide as the other, the calendar joined at each
// well's end rather than a button of its own under them, and its legend in
// a field label's style unless it is the page's question.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Future<void> _pump(WidgetTester tester, {bool isQuestion = false}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
      debugShowCheckedModeBanner: false,
      home: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: 298,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CivicTextField(labelText: 'Budget in hours'),
                CivicDateRangePicker(
                  labelText: 'Dates',
                  isQuestion: isQuestion,
                  value: RawDateRange(
                    DateTime(2026, 9, 7),
                    DateTime(2026, 12, 18),
                  ),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027, 12, 31),
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

TextStyle _styleOf(WidgetTester tester, String words) {
  final text = find.text(words).first;
  return DefaultTextStyle.of(tester.element(text)).style
      .merge(tester.widget<Text>(text).style);
}

void main() {
  testWidgets('its legend in a field label\'s style', (tester) async {
    await _pump(tester);
    final legend = _styleOf(tester, 'Dates');
    final label = _styleOf(tester, 'Budget in hours');
    expect(legend.fontSize, label.fontSize);
    expect(legend.fontWeight, label.fontWeight);
  });

  testWidgets('a question\'s legend stands larger', (tester) async {
    await _pump(tester, isQuestion: true);
    expect(
      _styleOf(tester, 'Dates').fontSize,
      greaterThan(_styleOf(tester, 'Budget in hours').fontSize!),
    );
  });

  testWidgets('From over To, the two wells one width', (tester) async {
    await _pump(tester);
    final wells = find.byType(RawDateField);
    expect(wells, findsNWidgets(2));
    final from = tester.getRect(wells.at(0));
    final to = tester.getRect(wells.at(1));
    expect(to.width, from.width);
    expect(to.left, from.left);
    expect(to.top, greaterThan(from.bottom));
  });

  testWidgets('the calendar joined at each well\'s end, none under them', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Choose dates'), findsNothing);
    expect(find.bySemanticsLabel('Choose dates'), findsNWidgets(2));
    final controls = find.byType(CivicIconButton);
    expect(controls, findsNWidgets(2));
    final wells = find.byType(RawDateField);
    for (var i = 0; i < 2; i++) {
      final well = tester.getRect(wells.at(i));
      final control = tester.getRect(controls.at(i));
      expect(control.right, moreOrLessEquals(well.right, epsilon: 0.5));
      expect(control.top, moreOrLessEquals(well.top, epsilon: 0.5));
      expect(control.bottom, moreOrLessEquals(well.bottom, epsilon: 0.5));
    }
  });

  testWidgets('a joined control opens the calendar; Escape gives the focus '
      'back to it', (tester) async {
    await _pump(tester);
    final control = find.byType(CivicIconButton).last;
    await tester.tap(control);
    await tester.pumpAndSettle();
    expect(find.byType(CivicCalendar), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(CivicCalendar), findsNothing);
    // By the keyboard: Enter on the control opens it, Escape brings the
    // focus back.
    final box = tester.getRect(control);
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final at = FocusManager.instance.primaryFocus?.rect.center;
      if (at != null && box.contains(at)) break;
    }
    expect(
      box.contains(FocusManager.instance.primaryFocus!.rect.center),
      isTrue,
    );
    final node = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(CivicCalendar), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(CivicCalendar), findsNothing);
    expect(FocusManager.instance.primaryFocus, node);
  });
}
