import 'package:windows_95_ui/windows_95_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  static const pageSize = 2;
  final stock = [('Ink', 12), ('Paper', 4), ('Pens', 8)];
  Set<(String, int)> selected = const {};
  int column = 0, page = 0;
  bool ascending = true;

  void sort(int by) => setState(() {
    ascending = by != column || !ascending;
    column = by;
    stock.sort((a, b) {
      final order = by == 0 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
      return ascending ? order : -order;
    });
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Win95Table<(String, int)>(
            semanticLabel: 'Stock',
            columns: [
              Win95TableColumn(
                label: 'Item',
                textOf: (item) => item.$1,
                width: 200,
              ),
              Win95TableColumn(
                label: 'Units',
                textOf: (item) => '${item.$2}',
                numeric: true,
              ),
            ],
            rows: stock.skip(page * pageSize).take(pageSize).toList(),
            selected: selected,
            onSelected: (items) => setState(() => selected = items),
            multiple: true,
            sortColumnIndex: column,
            sortAscending: ascending,
            onSort: sort,
          ),
          Win95Pagination(
            page: page,
            pageCount: (stock.length / pageSize).ceil(),
            onChanged: (next) => setState(() => page = next),
          ),
        ],
      ),
    ),
  );
}
