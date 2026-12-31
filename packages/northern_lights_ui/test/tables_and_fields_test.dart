// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => AuroraApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => AuroraDataTable<String>(
      controller: _kept(
        AuroraDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [AuroraDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cellBuilder: (context, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => AuroraTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
