# Table: `MacOs9Table`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`MacOs9DescriptionList`](description-list.md) for the facts of one item.
- [`MacOs9ListTile`](list-row.md) for items with one or two facts.

## How it is made

`MacOs9Table<T>(…)`

- `required List<MacOs9TableColumn<T>> columns`: The columns, from the start to the end.
- `required List<T> rows`: The rows, from top to bottom; null in a tree.
- `required Set<T> selected`: The chosen rows, outside a tree.
- `required ValueChanged<Set<T>>? onSelected`: Called with the chosen rows, also when the only one is pressed once more; null when none can be chosen, except in a tree.
- `bool multiple = false`: Whether several can be chosen, with Shift or Command and a click; outside a Mac it is Ctrl.
- `ValueChanged<T>? onActivate`: Called for a row with a double click or Enter.
- `int? sortColumnIndex`: The index of the column that the rows are sorted by; null for none.
- `bool sortAscending = true`: Whether they go up in that column.
- `void Function(int, bool)? onSort`: Called to sort the rows by another column or the other way round; null when the head can't be pressed.
- `Widget? Function(T)? iconOf`: An icon before the first text of a row, 16 pixels wide and high; null for none.
- `bool Function(T)? isChecked`: Whether the checkbox at the start of a row is checked; null when the rows have none.
- `void Function(T, bool)? onChecked`: Called with the new value of a row's checkbox, by a press on it or Space.
- `bool hasFrame = true`: Whether there is a line round it.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader.

`MacOs9Table<T>.tree(…)`: A table of a tree, whose rows open with the triangle before them. Also takes `required MacOs9TreeController<T> controller`. Without `rows`, `selected`, `multiple`.

## Its pieces

`MacOs9TableColumn<T>(…)`: A column of a `MacOs9Table`.

- `required String label`: The name at its top.
- `required String Function(T) textOf`: The text of a row in this column.
- `int width = 100`: The width at first, in pixels; larger text makes it as much wider.
- `bool numeric = false`: Whether it has numbers, which stand at the end of the column.

Used with it: [`MacOs9Button`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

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
```
