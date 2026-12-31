// testTableRows on a table drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/table_rows.dart';

void main() {
  testTableRows(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    table: _Table.new,
  );
}

class _Table extends StatefulWidget {
  const _Table(this.rows);

  final List<String> rows;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  late final _controller = RawDataTableController<String>(
    columns: const [RawDataColumn(id: 'item', label: 'Item')],
    rows: widget.rows,
    rowKey: (row) => row,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawDataTable<String>(
    controller: _controller,
    headerBuilder: (context, column, _, _) => Text(column.label),
    cellBuilder: (context, row, _) => Text(row),
    rowBuilder: (context, row, cells) =>
        SizedBox(height: 40, child: Row(children: cells)),
  );
}
