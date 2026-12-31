// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => HologramApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => HologramDataTable<String>(
      controller: _kept(
        HologramDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [HologramDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      selectable: true,
      cellBuilder: (context, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => HologramTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
