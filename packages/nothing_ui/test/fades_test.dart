// A table row that is chosen goes straight to its ground, in light and in dark mode.
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

void main() {
  for (final theme in [NothingThemeData.light(), NothingThemeData.dark()]) {
    final mode = theme.colors.isDark ? 'dark' : 'light';
    testWidgets('a chosen row, $mode', (tester) async {
      final controller = NothingDataTableController<String>(
        rows: const ['Ink', 'Paper'],
        rowKey: (row) => row,
        columns: const [NothingDataColumn(id: 'item', label: 'Item')],
      );
      addTearDown(controller.dispose);
      await show(
        tester,
        ColoredBox(
          color: theme.colors.page,
          child: NothingDataTable<String>(
            controller: controller,
            selectable: true,
            cellBuilder: (context, row, _) => Text(row),
          ),
        ),
        theme: theme,
      );
      // In the row, far from its words.
      final place = Offset(
        tester.getTopLeft(find.byType(NothingDataTable<String>)).dx + 300,
        tester.getCenter(find.text('Ink')).dy,
      );
      final from = (await pixel(tester, place)).computeLuminance();
      await tester.tapAt(place);
      final way = <double>[];
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        way.add((await pixel(tester, place)).computeLuminance());
      }
      await tester.pumpAndSettle();
      final to = (await pixel(tester, place)).computeLuminance();
      expect((to - from).abs(), greaterThan(0.01));
      final (low, high) = from < to ? (from, to) : (to, from);
      for (final light in way) {
        expect(light, inInclusiveRange(low - 0.02, high + 0.02));
      }
    });
  }
}
