import 'package:windows_95_ui/windows_95_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  static const orders = [
    (name: 'A-104', total: 48),
    (name: 'A-105', total: 12),
    (name: 'A-106', total: 30),
  ];
  static const contents = {
    'A-104': ['Two field guides', 'A tote bag'],
    'A-105': ['One set of postcards'],
    'A-106': ['Three notebooks'],
  };

  // What is in an order has no total of its own.
  final rows = Win95TreeController<({String name, int? total})>(
    roots: orders,
    childrenOf: (row) => [
      if (row.total != null)
        for (final name in contents[row.name]!) (name: name, total: null),
    ],
  );
  int column = 0;
  bool ascending = true;

  void sort(int by) => setState(() {
    ascending = by != column || !ascending;
    column = by;
    final sorted = [...orders]
      ..sort((a, b) {
        final order = by == 0
            ? a.name.compareTo(b.name)
            : a.total.compareTo(b.total);
        return ascending ? order : -order;
      });
    rows.roots = sorted;
  });

  @override
  void dispose() {
    rows.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Win95Table<({String name, int? total})>.tree(
        semanticLabel: 'Orders',
        controller: rows,
        columns: [
          Win95TableColumn(
            label: 'Order',
            textOf: (row) => row.name,
            width: 180,
          ),
          Win95TableColumn(
            label: 'Total',
            textOf: (row) => row.total == null ? '' : '\$${row.total}',
            numeric: true,
          ),
        ],
        sortColumnIndex: column,
        sortAscending: ascending,
        onSort: sort,
      ),
    ),
  );
}
