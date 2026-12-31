// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => StudioApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => StudioDataTable<String>(
      controller: _kept(
        StudioTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [StudioDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cell: (row, _) => row,
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => StudioTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
