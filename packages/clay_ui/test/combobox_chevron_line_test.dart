import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_ui.dart';
import 'package:clay_ui/src/clay/shared/menu.dart';

// In a form a combobox's chevron and a date field's calendar stand on one
// centre line, the middle of the field's round end: the chevron stood 6
// further in.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets('chevron and calendar share a centre (${direction.name})', (
      t,
    ) async {
      await t.pumpWidget(
        ClayApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClayCombobox<String>(
                      labelText: 'Project',
                      value: 'a',
                      options: const ['a', 'b'],
                      displayStringForOption: (v) => v,
                      onSelected: (_) {},
                    ),
                    ClayDatePicker(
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
      await t.pump();
      final chevron = t.getCenter(
        find
            .descendant(
              of: find.byType(ClayCombobox<String>),
              matching: find.byWidgetPredicate(
                (w) => w is CustomPaint && w.painter is ClayChevronPainter,
              ),
            )
            .first,
      );
      final calendar = t.getCenter(
        find
            .descendant(
              of: find.byType(ClayDatePicker),
              matching: find.byType(Icon),
            )
            .last,
      );
      expect(chevron.dx, closeTo(calendar.dx, 0.5));
      await t.pumpWidget(const SizedBox());
    });
  }
}
