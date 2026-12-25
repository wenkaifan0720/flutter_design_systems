# Table in Civic

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/civic.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/civic.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/civic.md) for items with one or two facts.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Compare costs

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  final orders = RawDataTableController<(String, int)>(
    rows: const [('Paper', 4), ('Ink', 7)],
    columns: const [
      RawDataColumn(id: 'item', label: 'Item'),
      RawDataColumn(id: 'cost', label: 'Cost', numeric: true),
    ],
  );
  @override
  void dispose() {
    orders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CivicTable<(String, int)>(
            controller: orders,
            cellBuilder: (context, item, column) => Text(
              column.id == 'item'
                  ? item.$1
                  : '£${item.$2 * (doubleOrder ? 2 : 1)}',
            ),
          ),
          const SizedBox(height: 12),
          CivicButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `controller`: The rows, the columns and the table's view of them.
- `cellBuilder`: Builds the widget for a row and column.
- `caption`: What the table shows, over it.
- `selectable`: Whether rows can be ticked.
- `onActivate`: Handles activation of a row.
- `style`: Overrides for this table's look.

API: [CivicTable](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicTable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the quantity action to change the figures. Reading the cells takes no keyboard activation.
- **Screen readers.** Read each item with its amount. Look for the same association after changing the quantity.
- **Direction and type.** Compare the wide columns with the phone layout, then switch direction. Larger type may wrap labels or make a table scroll.
