// Two months side by side each turn from their outer side only: the weeks
// under them stand level whether a month shows a key or none, and a screen
// reader meets no key that isn't shown.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadSora);

  for (final (name, month) in [
    ('the first months', DateTime(2026, 9)),
    ('months between', DateTime(2026, 11)),
    ('the last months', DateTime(2027)),
  ]) {
    testWidgets('$name: the weekdays stand level', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 800);
      addTearDown(tester.view.reset);
      await pumpHost(
        tester,
        HologramDateRangePicker(
          labelText: 'Stay',
          value: HologramDateRange(
            start: month.add(const Duration(days: 4)),
            end: month.add(const Duration(days: 6)),
          ),
          firstDate: DateTime(2026, 9),
          lastDate: DateTime(2027, 2, 20),
          onChanged: (_) {},
        ),
      );
      await tester.tap(find.byType(HologramDateRangePicker));
      await tester.pumpAndSettle();
      final days = find.text('Mo');
      expect(days, findsNWidgets(2));
      expect(tester.getTopLeft(days.first).dy, tester.getTopLeft(days.last).dy);
      expect(
        find.bySemanticsLabel('Previous month'),
        month == DateTime(2026, 9) ? findsNothing : findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Next month'),
        month == DateTime(2027) ? findsNothing : findsOneWidget,
      );
      handle.dispose();
    });
  }
}
