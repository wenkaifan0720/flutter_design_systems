// The rows of a table with a mouse and by keys, and the menu of a text field.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  Widget app(Widget home) => TermApp(home: home);

  testTableRows(
    app: app,
    table: (rows) => TermDataTable<String>(
      controller: _kept(
        RawDataTableController(
          rows: rows,
          rowKey: (row) => row,
          columns: const [RawDataColumn(id: 'item', label: 'Item')],
        ),
      ),
      widths: const {'item': 9},
      cellBuilder: (context, row, _) => Text(row),
    ),
  );

  testFieldMenu(
    app: app,
    field: (controller) => TermTextField(controller: controller),
  );
}

T _kept<T extends ChangeNotifier>(T controller) {
  addTearDown(controller.dispose);
  return controller;
}
