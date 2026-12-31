// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => AntApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => AntDataTable<String>(
      controller: _kept(
        AntDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [AntDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cellBuilder: (context, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => AntInput(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
