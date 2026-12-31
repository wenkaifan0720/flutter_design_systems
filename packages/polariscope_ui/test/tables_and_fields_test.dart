// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => PolariscopeApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => PolariscopeDataTable<String>(
      controller: _kept(
        PolariscopeDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [PolariscopeDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cellBuilder: (context, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => PolariscopeTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
