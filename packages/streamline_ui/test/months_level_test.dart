// Months side by side stand level; where they have no room they stack.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  Future<List<Rect>> mondays(
    WidgetTester tester, {
    required int months,
    required double width,
    bool seated = false,
  }) async {
    tester.view
      ..physicalSize = const Size(1300, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final Widget calendar = StreamlineCalendar.range(
      months: months,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2027, 12, 31),
      currentDate: DateTime(2026, 11, 20),
      onRangeChanged: (_) {},
    );
    await tester.pumpWidget(
      host(
        SizedBox(
          width: width,
          child: seated ? StreamlineCard(child: calendar) : calendar,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final found = find.textContaining(RegExp('^mo', caseSensitive: false));
    expect(found, findsNWidgets(months));
    return [for (var i = 0; i < months; i++) tester.getRect(found.at(i))];
  }

  for (final months in [2, 3]) {
    testWidgets('$months months side by side stand level', (tester) async {
      final rows = await mondays(tester, months: months, width: 1200);
      expect({for (final row in rows) row.top}, hasLength(1));
      expect(
        find.bySemanticsLabel(RegExp('month', caseSensitive: false)),
        findsNWidgets(2),
      );
    });
  }

  for (final seated in [false, true]) {
    testWidgets('on a phone they stack${seated ? ', on a card' : ''}', (
      tester,
    ) async {
      final rows = await mondays(tester, months: 2, width: 358, seated: seated);
      expect(rows[1].left, rows[0].left);
      expect(rows[1].top, greaterThan(rows[0].bottom + 200));
      // Both keys stand on the first month.
      for (final key in ['Previous month', 'Next month']) {
        expect(
          tester.getRect(find.bySemanticsLabel(key)).bottom,
          lessThan(rows[0].top),
        );
      }
    });
  }
}
