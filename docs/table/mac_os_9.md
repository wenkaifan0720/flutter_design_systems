# Table in Mac OS 9

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/mac_os_9.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/mac_os_9.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/mac_os_9.md) for items with one or two facts.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Compare costs

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 260),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MacOs9Table<(String, int)>(
            semanticLabel: 'Costs',
            columns: [
              MacOs9TableColumn(
                label: 'Item',
                textOf: (item) => item.$1,
                width: 140,
              ),
              MacOs9TableColumn(
                label: 'Cost',
                textOf: (item) => '£${doubleOrder ? item.$2 * 2 : item.$2}',
                numeric: true,
              ),
            ],
            rows: const [('Paper', 4), ('Ink', 7)],
            selected: const {},
            // Its rows are only to read.
            onSelected: null,
          ),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns, from the start to the end.
- `rows`: The rows, from top to bottom; null in a tree.
- `selected`: The chosen rows, outside a tree.
- `onSelected`: Called with the chosen rows, also when the only one is pressed once more; null when none can be chosen, except in a tree.
- `multiple`: Whether several can be chosen, with Shift or Command and a click; outside a Mac it is Ctrl.
- `onActivate`: Called for a row with a double click or Enter.
- `sortColumnIndex`: The index of the column that the rows are sorted by; null for none.
- `sortAscending`: Whether they go up in that column.
- `onSort`: Called to sort the rows by another column or the other way round; null when the head can't be pressed.
- `iconOf`: An icon before the first text of a row, 16 pixels wide and high; null for none.
- `isChecked`: Whether the checkbox at the start of a row is checked; null when the rows have none.
- `onChecked`: Called with the new value of a row's checkbox, by a press on it or Space.
- `hasFrame`: Whether there is a line round it.
- `semanticLabel`: The name for a screen reader.
- `controller`: The tree; null in a table without one.

API: [MacOs9Table](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Table-class.html)

## Parameters of MacOs9TableColumn

- `label`: The name at its top.
- `textOf`: The text of a row in this column.
- `width`: The width at first, in pixels; larger text makes it as much wider.
- `numeric`: Whether it has numbers, which stand at the end of the column.

API: [MacOs9TableColumn](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9TableColumn-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column is at the reading start. With larger text its words wrap, or the table scrolls sideways.
