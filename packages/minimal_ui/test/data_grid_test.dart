import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/data_grid.dart';

void main() {
  Widget app(Widget home) => MinimalApp(
    light: MinimalThemeData.standard(Brightness.light),
    dark: MinimalThemeData.standard(Brightness.dark),
    brightness: Brightness.light,
    home: home,
  );

  testDataGrid(
    app: app,
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        MinimalDataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    waiting: find.byType(FractionallySizedBox),
  );

  Future<void> show(
    WidgetTester t,
    RawDataGridController<_Work> work, {
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) async {
    addTearDown(work.dispose);
    await t.pumpWidget(
      app(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 600,
            height: 400,
            child: MinimalDataGrid(
              controller: work,
              semanticLabel: 'Work',
              cellBuilder: cellBuilder,
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  RawDataGridController<_Work> list() => RawDataGridController(
    rows: [
      for (var i = 0; i < 20; i++) _Work('Task $i', i + .5, isBilled: i.isEven),
    ],
    columns: [
      const RawDataGridColumn.selection(),
      ..._columns,
      RawDataGridColumn.yesNo(
        id: 'billed',
        label: 'Billed',
        width: 100,
        valueOf: (work) => work.isBilled,
      ),
    ],
  );

  testWidgets('a yes is a check mark', (t) async {
    await show(t, list());
    expect(find.text('Yes'), findsNothing);
    expect(find.bySemanticsLabel('Yes'), findsWidgets);
  });

  testWidgets('a cell of your own stands in place of the text', (t) async {
    await show(
      t,
      list(),
      cellBuilder: (context, cell) => cell.column.id == 'name'
          ? MinimalStatusBadge(Text('${cell.index}!'))
          : null,
    );
    expect(find.text('3!'), findsOneWidget);
    expect(find.text('Task 3'), findsNothing);
    expect(find.text('3.5'), findsWidgets);
  });

  testWidgets('the check boxes are in a line, and "Total" is with the names', (
    t,
  ) async {
    await show(t, list());
    final boxes = find.byType(MinimalCheckbox);
    MinimalCheckbox box(int i) =>
        t.widgetList<MinimalCheckbox>(boxes).elementAt(i);
    expect(t.getCenter(boxes.at(0)).dx, t.getCenter(boxes.at(1)).dx);
    expect(
      t.getTopLeft(find.text('Total')).dx,
      t.getTopLeft(find.text('Task 0')).dx,
    );
    await t.tap(boxes.at(1));
    await t.pumpAndSettle();
    expect((box(0).value, box(0).mixed, box(1).value), (false, true, true));
  });

  testWidgets('the arrow of a tree turns, and its rows stand further in', (
    t,
  ) async {
    await show(
      t,
      RawDataGridController.tree(
        roots: const [
          _Work('Museum', 9, parts: [_Work('Maps', 9)]),
        ],
        childrenOf: (work) => work.parts,
        columns: _columns,
      ),
    );
    final museum = t.getTopLeft(find.text('Museum')).dx;
    double turn() => t
        .widget<RotationTransition>(find.byType(RotationTransition).first)
        .turns
        .value;
    expect(turn(), 0);
    await t.tapAt(t.getTopLeft(find.text('Museum')) + const Offset(-16, 8));
    await t.pumpAndSettle();
    expect(turn(), .25);
    expect(t.getTopLeft(find.text('Maps')).dx, museum + 16);
  });
}

final _columns = [
  RawDataGridColumn<_Work>.text(
    id: 'name',
    label: 'Name',
    width: 200,
    valueOf: (work) => work.name,
  ),
  RawDataGridColumn<_Work>.number(
    id: 'hours',
    label: 'Hours',
    width: 100,
    hasTotal: true,
    valueOf: (work) => work.hours,
  ),
];

@immutable
class _Work {
  const _Work(
    this.name,
    this.hours, {
    this.isBilled = false,
    this.parts = const [],
  });

  final String name;
  final double hours;
  final bool isBilled;
  final List<_Work> parts;
}
