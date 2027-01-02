# Table in Windows 95

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/windows_95.md) for rows people sort.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/windows_95.md) for the facts of one item.
- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/windows_95.md) for items with one or two facts.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Compare costs

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95Table<(String, int)>(
            semanticLabel: 'Costs',
            columns: [
              Win95TableColumn(
                label: 'Item',
                textOf: (item) => item.$1,
                width: 140,
              ),
              Win95TableColumn(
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
          Win95Button(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: CompareCosts()),
  ),
);
```

## Parameters

- `columns`: The columns, from the start to the end.
- `rows`: The rows, from top to bottom; none in a tree, which has them in its `controller`.
- `selected`: The chosen rows, outside a tree.
- `onSelected`: Called with the chosen rows; null when none can be chosen, except in a tree.
- `multiple`: Whether several can be chosen, with Ctrl or Shift and a click.
- `onActivate`: Called for a row with a double click or Enter.
- `sortColumnIndex`: The index of the column that the rows are sorted by, which has an arrow after its name; null for none.
- `sortAscending`: Whether they go up in that column.
- `onSort`: Called with the index of a column whose name is pressed, to sort the rows by it, or the other way round when they are sorted by it already; null when the names can't be pressed.
- `iconOf`: An icon before the first text of a row, 16 pixels wide and high; null for none.
- `isBold`: Whether a row has bold letters, such as the one in work; null for none.
- `isChecked`: Whether the checkbox at the start of a row is checked; null when the rows have none.
- `onChecked`: Called with the new value of a row's checkbox, by a press on it or Space.
- `flatCheckboxes`: Whether the checkboxes have one line round them in place of a sunk edge, which is quieter in a long list.
- `semanticLabel`: The name for a screen reader.
- `controller`: The tree; null in a table without one.

API: [Win95Table](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Table-class.html)

## Parameters of Win95TableColumn

- `label`: The name at its top.
- `textOf`: The text of a row in this column.
- `width`: The width at first, in pixels; larger text makes it as much wider.
- `numeric`: Whether it has numbers, which stand at the end of the column.

API: [Win95TableColumn](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95TableColumn-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus. Only controls in its cells do.
- **Screen readers.** Give every column a heading, so that a figure can be told by its column.
- **Direction and type.** The first column is at the reading start. With larger text its words wrap, or the table scrolls sideways.
