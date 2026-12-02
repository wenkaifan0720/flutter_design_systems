// An unset date picker opens with nothing chosen, as ui_core's
// RawCalendarDatePicker does: today is marked as today, not as the choice,
// and Done with no day picked leaves the value unset. (minimal_ui 0.10 seeded
// its draft with today, so the calendar drew today chosen and Done set it.)
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

Widget _app(Widget child) => MaterialApp(
  builder: (context, app) => MinimalHost(
    light: MinimalThemeData.standard(Brightness.light),
    dark: MinimalThemeData.standard(Brightness.dark),
    brightness: Brightness.light,
    child: app!,
  ),
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(24), child: child),
  ),
);

final DateTime _today = DateTime(2026, 3, 2);

/// Today's day in the open calendar, by its spoken name.
Finder _todayCell() => find.bySemanticsLabel(RegExp(r', Today$'));

void main() {
  setUpAll(minimalLoadFonts);

  for (final confirm in [false, true]) {
    testWidgets('an unset picker opens with no day chosen '
        '(${confirm ? 'sheet, Done' : 'popover, Escape'})', (tester) async {
      final semantics = tester.ensureSemantics();
      final picked = <DateTime>[];
      await tester.pumpWidget(
        _app(
          MinimalDatePicker(
            labelText: 'Due',
            value: null,
            mode: MinimalDatePickerMode.date,
            currentDate: _today,
            confirmSelection: confirm,
            onChanged: picked.add,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Due, date')));
      await tester.pumpAndSettle();
      expect(_todayCell(), findsOneWidget);
      expect(tester.getSemantics(_todayCell()), isSemantics(isSelected: false));
      if (confirm) {
        await tester.tap(find.text('Done'));
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }
      await tester.pumpAndSettle();
      expect(_todayCell(), findsNothing);
      expect(picked, isEmpty);
      semantics.dispose();
    });
  }

  testWidgets('a day picked in the sheet is the value Done gives', (
    tester,
  ) async {
    final picked = <DateTime>[];
    await tester.pumpWidget(
      _app(
        MinimalDatePicker(
          labelText: 'Due',
          value: null,
          mode: MinimalDatePickerMode.date,
          currentDate: _today,
          confirmSelection: true,
          onChanged: picked.add,
        ),
      ),
    );
    final semantics = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Due, date')));
    await tester.pumpAndSettle();
    await tester.tap(_todayCell());
    await tester.pumpAndSettle();
    expect(tester.getSemantics(_todayCell()), isSemantics(isSelected: true));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(picked, hasLength(1));
    expect(DateUtils.isSameDay(picked.single, _today), isTrue);
    semantics.dispose();
  });
}
