// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => CivicApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => CivicTable<String>(
      controller: _kept(
        RawDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [RawDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      selectable: true,
      cellBuilder: (context, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => CivicTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
