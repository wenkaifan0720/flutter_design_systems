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

  GlassTable table({required bool phone}) => GlassTable(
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
          cells: [
            phone
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item),
                      Opacity(
                        opacity: .6,
                        child: Text(
                          '$units units',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ],
                  )
                : Text(item),
            Text('$units'),
          ],
        ),
    ],
  );

  // On a phone the table shows its first column alone, without titles: the
  // units stand under the name there, and a menu sorts the rows.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 600 ||
            GlassDevice.of(context) == GlassDevice.desktop) {
          return SizedBox(height: 220, child: table(phone: false));
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sort by'),
                  GlassMenuPicker<int>(
                    semanticLabel: 'Sort by',
                    value: column ?? 0,
                    options: const [0, 1],
                    labelOf: (index) => index == 0 ? 'Item' : 'Units',
                    onChanged: (index) => sort(index, true),
                  ),
                ],
              ),
            ),
            table(phone: true),
          ],
        );
      },
    ),
  );
}
