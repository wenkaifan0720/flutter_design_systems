// The data grid, by the questions all design systems get, and what is this one's own.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:ui_core_test/data_grid.dart';

import 'app.dart';

typedef _Work = ({String task, String client, double hours, bool done});

const List<_Work> _works = [
  (task: 'Water the beds', client: 'Garden', hours: 1.5, done: true),
  (task: 'Mend the gate', client: 'Garden', hours: 3, done: false),
  (task: 'Call the printer', client: 'Fair', hours: .5, done: false),
  (task: 'Order lamps', client: 'Fair', hours: 2, done: true),
];

RawDataGridController<_Work> _controller({
  List<String> groupBy = const [],
  bool selects = false,
}) {
  final controller = RawDataGridController<_Work>(
    rows: _works,
    rowKey: (work) => work.task,
    groupBy: groupBy,
    columns: [
      if (selects) const RawDataGridColumn.selection(),
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        valueOf: (work) => work.task,
      ),
      RawDataGridColumn.text(
        id: 'client',
        label: 'Client',
        valueOf: (work) => work.client,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        hasTotal: true,
        valueOf: (work) => work.hours,
      ),
    ],
  );
  addTearDown(controller.dispose);
  return controller;
}

Widget _grid(
  RawDataGridController<_Work> controller, {
  ValueChanged<RawTableLayout>? onLayoutChanged,
}) => SizedBox(
  width: 360,
  height: 200,
  child: MacOs9DataGrid(
    controller: controller,
    semanticLabel: 'Work',
    onLayoutChanged: onLayoutChanged,
  ),
);

void main() {
  testDataGrid(
    app: (home) => MacOs9App(home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) => Builder(
      // The size of the text changes inside the page.
      builder: (context) => MacOs9Theme(
        data: MacOs9Theme.of(context),
        child: MacOs9DataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
      ),
    ),
    waiting: find.byType(MacOs9Skeleton),
  );

  testWidgets('a press on the box of a group closes it', (tester) async {
    await tester.pumpWidget(app(_grid(_controller(groupBy: ['client']))));
    await tester.pumpAndSettle();
    expect(find.text('(2)'), findsNWidgets(2));
    expect(find.text('Mend the gate'), findsOneWidget);
    final name = tester.getRect(find.text('Garden').first);
    await tester.tapAt(
      name.centerLeft - const Offset(10, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.text('Mend the gate'), findsNothing);
    expect(find.text('Order lamps'), findsOneWidget);
  }, variant: desktop);

  testWidgets('the menu of a cell names the keys, and with a finger none', (
    tester,
  ) async {
    await tester.pumpWidget(app(_grid(_controller())));
    await tester.pumpAndSettle();
    final touched = defaultTargetPlatform == TargetPlatform.iOS;
    final at = tester.getCenter(find.text('Mend the gate'));
    touched
        ? await tester.longPressAt(at)
        : await tester.tapAt(at, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('⌘'), touched ? findsNothing : findsOneWidget);
  }, variant: both);

  testWidgets('a press beside the menu of a heading closes it', (tester) async {
    await tester.pumpWidget(app(_grid(_controller(), onLayoutChanged: (_) {})));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tapAt(
        tester.getCenter(find.text('Client')),
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Hide'), findsOneWidget, reason: '$i');
      await tester.tapAt(
        tester.getCenter(find.text('Order lamps')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Hide'), findsNothing, reason: '$i');
    }
  }, variant: desktop);

  testWidgets('a press beside a checkbox checks the row', (tester) async {
    final controller = _controller(selects: true);
    await tester.pumpWidget(app(_grid(controller)));
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byType(MacOs9Checkbox).at(1));
    await tester.tapAt(box.centerLeft - const Offset(5, 0));
    await tester.pumpAndSettle();
    expect(controller.selectedRows.map((work) => work.task), [
      'Water the beds',
    ]);
  }, variant: both);

  testWidgets('the bar at the side begins under the headings', (tester) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 100,
          height: 70,
          child: MacOs9DataGrid(controller: _controller()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bars = [
      for (final bar in find.byType(MacOs9Scrollbar).evaluate())
        if (!bar.size!.isEmpty) tester.getRect(find.byWidget(bar.widget)),
    ];
    expect(bars, hasLength(2));
    expect(
      bars.first.top,
      closeTo(tester.getRect(find.text('Task')).bottom + 5, 1),
    );
    expect(bars.first.bottom, bars.last.top);
  }, variant: desktop);
}
