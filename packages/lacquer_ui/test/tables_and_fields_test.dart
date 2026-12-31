// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => LacquerApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => LacquerDataTable<String>(
      controller: _kept(
        LacquerTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [LacquerDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cellBuilder: (_, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => LacquerTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
