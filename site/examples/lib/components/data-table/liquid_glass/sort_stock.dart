import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = [('Ink', 12), ('Paper', 4), ('Pens', 8)];
  int? column;
  bool ascending = true;
  String? chosen;

  void sort(int index, bool up) => setState(() {
    column = index;
    ascending = up;
    stock.sort((a, b) {
      final order = index == 0 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
      return up ? order : -order;
    });
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620, maxHeight: 220),
    child: GlassTable(
      sortColumnIndex: column,
      sortAscending: ascending,
      columns: [
        GlassTableColumn(label: const Text('Item'), onSort: sort),
        GlassTableColumn(label: const Text('Units'), onSort: sort),
      ],
      rows: [
        for (final (item, units) in stock)
          GlassTableRow(
            key: ValueKey(item),
            selected: chosen == item,
            onSelectChanged: (on) => setState(() => chosen = on ? item : null),
            cells: [Text(item), Text('$units')],
          ),
      ],
    ),
  );
}
