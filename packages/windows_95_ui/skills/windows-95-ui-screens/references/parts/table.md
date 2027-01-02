# Table: `Win95Table`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`Win95DescriptionList`](description-list.md) for the facts of one item.
- [`Win95ListTile`](list-row.md) for items with one or two facts.

## How it is made

`Win95Table<T>(…)`

- `required List<Win95TableColumn<T>> columns`: The columns, from the start to the end.
- `required List<T> rows`: The rows, from top to bottom; none in a tree, which has them in its `controller`.
- `required Set<T> selected`: The chosen rows, outside a tree.
- `required ValueChanged<Set<T>>? onSelected`: Called with the chosen rows; null when none can be chosen, except in a tree.
- `bool multiple = false`: Whether several can be chosen, with Ctrl or Shift and a click.
- `ValueChanged<T>? onActivate`: Called for a row with a double click or Enter.
- `int? sortColumnIndex`: The index of the column that the rows are sorted by, which has an arrow after its name; null for none.
- `bool sortAscending = true`: Whether they go up in that column.
- `ValueChanged<int>? onSort`: Called with the index of a column whose name is pressed, to sort the rows by it, or the other way round when they are sorted by it already; null when the names can't be pressed.
- `Widget? Function(T)? iconOf`: An icon before the first text of a row, 16 pixels wide and high; null for none.
- `bool Function(T)? isBold`: Whether a row has bold letters, such as the one in work; null for none.
- `bool Function(T)? isChecked`: Whether the checkbox at the start of a row is checked; null when the rows have none.
- `void Function(T, bool)? onChecked`: Called with the new value of a row's checkbox, by a press on it or Space.
- `bool flatCheckboxes = false`: Whether the checkboxes have one line round them in place of a sunk edge, which is quieter in a long list.
- `bool alwaysShowsSelection = false`: Whether what is chosen stays visible, in grey, while something else has the focus, for a list that decides what stands beside it.
- `bool autofocus = false`: Whether it takes the focus when it first appears, on the chosen row: there it shows what is chosen.
- `String? semanticLabel`: The name for a screen reader.

`Win95Table<T>.tree(…)`: A table of a tree, whose rows open with the small box before them. Also takes `required Win95TreeController<T> controller`. Without `rows`, `selected`, `multiple`.

## Its pieces

`Win95TableColumn<T>(…)`: A column of a `Win95Table`.

- `required String label`: The name at its top.
- `required String Function(T) textOf`: The text of a row in this column.
- `int width = 100`: The width at first, in pixels; larger text makes it as much wider.
- `bool numeric = false`: Whether it has numbers, which stand at the end of the column.

Used with it: [`Win95Button`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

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
```
