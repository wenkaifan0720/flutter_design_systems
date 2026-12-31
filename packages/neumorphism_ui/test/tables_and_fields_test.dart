// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => NeumorphicApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => NeumorphicDataTable<String>(
      controller: _kept(
        RawDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [RawDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      semanticLabel: 'Stock',
      cell: (row, _) => row,
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => NeumorphicTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
