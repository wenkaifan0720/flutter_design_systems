// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => FrostedApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => FrostedDataTable<String>(
      controller: _kept(
        RawDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [RawDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cellBuilder: (context, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) =>
        FrostedTextField(labelText: 'Name', controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
