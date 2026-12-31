// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  Widget app(Widget home) => WeApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => WeDataTable<String>(
      controller: _kept(
        WeDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [WeDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cellBuilder: (context, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => WeTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
