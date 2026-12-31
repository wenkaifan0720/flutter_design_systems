// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => GlossApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => GlossDataTable<String>(
      controller: _kept(
        GlossTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [GlossDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      cell: (row, _) => row,
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => GlossTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
