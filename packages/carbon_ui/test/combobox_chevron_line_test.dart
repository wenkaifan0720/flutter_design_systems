// In a form a combobox's chevron and a date field's calendar stand on one
// centre line, 24 from the field's end: the chevron stood at 19.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('chevron and calendar share a centre (${direction.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        CarbonApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CarbonCombobox<String>(
                      labelText: 'Project',
                      value: 'a',
                      options: const ['a', 'b'],
                      displayStringForOption: (v) => v,
                      onSelected: (_) {},
                    ),
                    CarbonDatePicker(
                      labelText: 'Due',
                      value: DateTime(2026, 12, 20),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040),
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final chevron = tester.getCenter(
        find.descendant(
          of: find.byType(CarbonCombobox<String>),
          matching: find.byWidgetPredicate(
            (w) => w is CarbonIcon && w.icon == CarbonIcons.chevronDown,
          ),
        ),
      );
      final calendar = tester.getCenter(
        find.descendant(
          of: find.byType(CarbonDatePicker),
          matching: find.byWidgetPredicate(
            (w) => w is CarbonIcon && w.icon == CarbonIcons.calendar,
          ),
        ),
      );
      expect(chevron.dx, closeTo(calendar.dx, 0.5));
    });
  }
}
