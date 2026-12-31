// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => MinimalApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => MinimalDataTable<String>(
      rows: rows,
      rowKey: (row) => row,
      columns: [MinimalDataColumn('Item', value: (row) => row)],
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => MinimalTextField(controller: controller),
  );
}
