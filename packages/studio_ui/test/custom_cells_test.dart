// An app's own glyph on a tab and its own widget in a table cell (audit 2,
// customisation): each sits where the part's words would, in their ink.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

Widget _app(Widget child) => StudioApp(
  theme: StudioThemeData.light(),
  brightness: Brightness.light,
  home: StudioScreen(body: child),
);

void main() {
  testWidgets('a tab\'s glyph stands before its name, in its legend\'s ink', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        StudioTabBar(
          tabs: const [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: StudioSpacing.tight,
              children: [Icon(LucideIcons.house), Text('Notes')],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: StudioSpacing.tight,
              children: [Icon(LucideIcons.search), Text('Search')],
            ),
          ],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final (name, glyph) in [
      ('Notes', LucideIcons.house),
      ('Search', LucideIcons.search),
    ]) {
      final words = find.text(name);
      final icon = find.byIcon(glyph);
      expect(icon, findsOneWidget);
      final ink = tester
          .widget<RichText>(
            find.descendant(of: words, matching: find.byType(RichText)),
          )
          .text
          .style!
          .color;
      final theme = IconTheme.of(tester.element(icon));
      expect(theme.color, ink, reason: name);
      expect(theme.size, StudioIconSizes.small, reason: name);
      expect(
        tester.getRect(icon).right,
        lessThan(tester.getRect(words).left),
        reason: name,
      );
      expect(
        (tester.getCenter(icon).dy - tester.getCenter(words).dy).abs(),
        lessThan(1.5),
        reason: name,
      );
    }
    final c = StudioThemeData.light().colors;
    expect(
      IconTheme.of(tester.element(find.byIcon(LucideIcons.house))).color,
      c.litLegend,
    );
  });

  testWidgets('a table cell of the app\'s own stands in the words\' place', (
    tester,
  ) async {
    final table = StudioTableController<String>(
      rows: const ['Pilot', 'Field notes'],
      rowKey: (r) => r,
      columns: const [
        StudioDataColumn<String>(id: 'title', label: 'Episode'),
        StudioDataColumn<String>(id: 'live', label: 'Live'),
      ],
    );
    addTearDown(table.dispose);
    await tester.pumpWidget(
      _app(
        StudioDataTable<String>(
          controller: table,
          cell: (row, _) => row,
          cellBuilder: (context, row, id) => id == 'live'
              ? StudioLamp(key: ValueKey('lamp $row'), on: row == 'Pilot')
              : null,
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The title column keeps its words; the live column holds the lamps.
    expect(find.text('Pilot'), findsOneWidget);
    expect(find.text('Field notes'), findsOneWidget);
    final lamp = find.byKey(const ValueKey('lamp Pilot'));
    expect(lamp, findsOneWidget);
    expect(find.byKey(const ValueKey('lamp Field notes')), findsOneWidget);
    // At the cell's start, where the column's name starts (a legend, set in
    // capitals).
    final head = find.byWidgetPredicate(
      (w) => w is Text && w.data?.toLowerCase() == 'live',
    );
    expect(tester.getRect(lamp).left, closeTo(tester.getRect(head).left, 0.5));
  });
}
