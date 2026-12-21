// A range picker's two months stand side by side in its panel, their names,
// weekdays and weeks level, and turn from the arrows at the outer ends.
// ignore_for_file: avoid_relative_lib_imports
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import '../example/lib/kit_gallery/kit.dart';
import 'screens_matrix.dart';

void main() {
  setUpAll(loadScreenFonts);

  for (final width in [700.0, 954.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      testWidgets('at ${width.round()}, ${direction.name}', (tester) async {
        final handle = tester.ensureSemantics();
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          kitApp(
            brightness: Brightness.light,
            direction: direction,
            home: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: CivicDateRangePicker(
                  labelText: 'When is your stay?',
                  value: RawDateRange(
                    DateTime(2026, 9, 12),
                    DateTime(2026, 9, 14),
                  ),
                  firstDate: DateTime(2026, 9),
                  lastDate: DateTime(2027, 9),
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byType(CivicIconButton).first);
        await tester.pumpAndSettle();
        final words = RawWidgetsLocalizations.of(
          tester.element(find.byType(CivicCalendar)),
        );
        void level(int month) {
          final first = words.formatMonthYear(DateTime(2026, month));
          final second = words.formatMonthYear(DateTime(2026, month + 1));
          final a = tester.getRect(find.text(first));
          final b = tester.getRect(find.text(second));
          expect(a.top, b.top);
          expect(
            direction == TextDirection.ltr
                ? a.right < b.left
                : b.right < a.left,
            isTrue,
            reason: '$first $a, $second $b',
          );
        }

        level(9);
        final weekdays = find.text(words.formatShortWeekday(DateTime.monday));
        expect(weekdays, findsNWidgets(2));
        expect(
          tester.getRect(weekdays.first).top,
          tester.getRect(weekdays.last).top,
        );
        // One arrow at each outer end, and no other for a screen reader.
        expect(
          find.bySemanticsLabel(words.previousMonthTooltip),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(words.nextMonthTooltip), findsOneWidget);
        await tester.tap(find.bySemanticsLabel(words.nextMonthTooltip));
        await tester.pumpAndSettle();
        level(10);
        handle.dispose();
      });
    }
  }
}
