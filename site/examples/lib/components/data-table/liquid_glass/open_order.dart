import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});

  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = [
    ('A-104', 48, 'Two field guides and a tote bag'),
    ('A-105', 12, 'One set of postcards'),
    ('A-106', 30, 'Three notebooks'),
  ];
  final open = <String>{};
  int? column;
  bool ascending = true;

  void sort(int index, bool up) => setState(() {
    column = index;
    ascending = up;
    orders.sort((a, b) {
      final order = index == 0 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
      return up ? order : -order;
    });
  });

  // On a phone the table shows its first column alone: the total stands under
  // the order there.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620, maxHeight: 260),
    child: LayoutBuilder(
      builder: (context, box) {
        final phone =
            box.maxWidth < 600 &&
            GlassDevice.of(context) != GlassDevice.desktop;
        return GlassTable(
          sortColumnIndex: column,
          sortAscending: ascending,
          columns: [
            GlassTableColumn(label: const Text('Order'), onSort: sort),
            GlassTableColumn(label: const Text('Total'), onSort: sort),
          ],
          rows: [
            for (final (id, total, items) in orders)
              GlassTableRow(
                key: ValueKey(id),
                cells: [
                  phone
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(id),
                            Opacity(
                              opacity: .6,
                              child: Text(
                                '\$$total',
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ],
                        )
                      : Text(id),
                  Text('\$$total'),
                ],
                detail: Text(items),
                expanded: open.contains(id),
                onExpansionChanged: (opens) =>
                    setState(() => opens ? open.add(id) : open.remove(id)),
              ),
          ],
        );
      },
    ),
  );
}
