// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => ClayApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => ClayDataTable<String>(
      controller: _kept(
        ClayTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [ClayDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cell: (row, _) => row,
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => ClayTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
