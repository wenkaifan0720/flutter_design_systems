// Brutal's open values beyond the theme's signature: any number of block
// colours, and a data table's cells as widgets.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the block colours are the named four unless given', () {
    const c = BrutalColors.light();
    expect(c.blocks, [c.lead, c.blue, c.pink, c.violet]);
    final five = c.copyWith(
      blocks: const [
        Color(0xFFFFD23F),
        Color(0xFF9FD3FF),
        Color(0xFFFFB3C7),
        Color(0xFFB9F6CA),
        Color(0xFFE1C4FF),
      ],
    );
    expect(five.blocks, hasLength(5));
    expect(five, isNot(c));
    expect(five.copyWith(), five);
    expect(five.onColor(const Color(0xFFB9F6CA)), five.onBlock);
    expect(BrutalColors.lerp(c, five, 1).blocks, five.blocks);
    expect(BrutalColors.lerp(c, five, 0).blocks, c.blocks);
  });

  test('a theme equals its own copy', () {
    for (final theme in [
      BrutalThemeData.light(),
      BrutalThemeData.dark(),
      BrutalThemeData(
        colors: const BrutalColors.light().copyWith(
          foreground: const Color(0xFF0F2A5C),
        ),
      ),
    ]) {
      expect(theme.copyWith(), theme);
    }
  });

  testWidgets('a data table draws a cell its builder gives', (tester) async {
    final rows = [
      {'name': 'Stoner', 'state': 'read'},
      {'name': 'Piranesi', 'state': 'to read'},
    ];
    final table = BrutalTableController<Map<String, String>>(
      rows: rows,
      columns: const [
        BrutalDataColumn(id: 'name', label: 'Name'),
        BrutalDataColumn(id: 'state', label: 'State'),
      ],
    );
    addTearDown(table.dispose);
    await tester.pumpWidget(
      BrutalApp(
        home: BrutalDataTable<Map<String, String>>(
          controller: table,
          cell: (row, column) => row[column] ?? '',
          cellBuilder: (context, row, column) => column == 'state'
              ? BrutalTag(Text(row['state']!))
              : Text(row['name']!),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BrutalTag), findsNWidgets(2));
    expect(find.text('Stoner'), findsOneWidget);
  });
}
