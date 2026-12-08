// A theme's checkbox glyphs stand in every checkbox mark: a checkbox on and
// mixed, a data table's chosen row and its heading when some or all rows are
// chosen. Terminal's own are `x` and `-`.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart';

import 'faces.dart';
import 'support/plain_page.dart';

final _theme = TermThemeData.light().copyWith(
  glyphs: TermGlyphs.standard.copyWith(checkbox: '✓', checkboxMixed: '~'),
);

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  home: TermTheme(
    data: _theme,
    child: Align(alignment: Alignment.topLeft, child: child),
  ),
);

void main() {
  setUpAll(loadFaces);

  test("Terminal's own checkbox glyphs are x and -", () {
    expect(TermGlyphs.standard.checkbox, 'x');
    expect(TermGlyphs.standard.checkboxMixed, '-');
    expect(
      TermGlyphs.standard.copyWith(checkbox: 'v'),
      isNot(TermGlyphs.standard),
    );
  });

  testWidgets("a checkbox draws the theme's marks on and mixed", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TermCheckbox(value: true, onChanged: (_) {}),
            TermCheckbox(value: null, tristate: true, onChanged: (_) {}),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('✓'), findsOneWidget);
    expect(find.text('~'), findsOneWidget);
    expect(find.text('x'), findsNothing);
    expect(find.text('-'), findsNothing);
  });

  testWidgets("a data table's chosen rows and heading draw the theme's marks", (
    tester,
  ) async {
    final rows = [
      {'id': '1482', 'took': '2m 14s'},
      {'id': '1481', 'took': '1m 58s'},
    ];
    final table = RawDataTableController<Map<String, String>>(
      rows: rows,
      rowKey: (r) => r['id']!,
      columns: const [
        RawDataColumn(id: 'id', label: 'run'),
        RawDataColumn(id: 'took', label: 'took'),
      ],
    );
    addTearDown(table.dispose);
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 400,
          height: 300,
          child: TermDataTable<Map<String, String>>(
            controller: table,
            widths: const {'id': 6, 'took': 7},
            cellBuilder: (context, run, column) => Text(run[column.id] ?? ''),
          ),
        ),
      ),
    );
    table.toggle(rows.first);
    await tester.pump();
    expect(find.text('[✓]'), findsOneWidget, reason: 'the chosen row');
    expect(find.text('[~]'), findsOneWidget, reason: 'the heading, some');
    table.selectAll();
    await tester.pump();
    expect(
      find.text('[✓]'),
      findsNWidgets(3),
      reason: 'both rows, the heading',
    );
    expect(find.textContaining('x'), findsNothing);
  });
}
