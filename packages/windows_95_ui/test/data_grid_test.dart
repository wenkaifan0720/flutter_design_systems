// The data grid, by the questions all design systems get, and what is its own.
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/data_grid.dart';

import 'app.dart';

typedef _Work = ({String task, String client, double hours, bool done});

const List<_Work> _works = [
  (task: 'Water the beds', client: 'Garden', hours: 1.5, done: true),
  (task: 'Mend the gate', client: 'Garden', hours: 3, done: false),
  (task: 'Call the printer', client: 'Fair', hours: .5, done: false),
  (task: 'Order lamps', client: 'Fair', hours: 2, done: true),
];

RawDataGridController<_Work> _controller({List<String> groupBy = const []}) {
  final controller = RawDataGridController<_Work>(
    rows: _works,
    rowKey: (work) => work.task,
    groupBy: groupBy,
    columns: [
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
  child: Win95DataGrid(
    controller: controller,
    semanticLabel: 'Work',
    onLayoutChanged: onLayoutChanged,
  ),
);

void main() {
  testDataGrid(
    app: (home) => Win95App(home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) => Builder(
      // The size of the text changes inside the page.
      builder: (context) => Win95Theme(
        data: Win95Theme.of(context),
        child: Win95DataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
      ),
    ),
    waiting: find.byType(Win95Skeleton),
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
    final touched = defaultTargetPlatform == TargetPlatform.android;
    final at = tester.getCenter(find.text('Mend the gate'));
    touched
        ? await tester.longPressAt(at)
        : await tester.tapAt(at, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Ctrl+C'), touched ? findsNothing : findsOneWidget);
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
}
