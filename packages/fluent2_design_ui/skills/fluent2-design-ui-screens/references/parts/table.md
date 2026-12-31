# Table: `Fluent2Table`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`Fluent2DataGrid`](data-table.md) for rows people sort.
- [`Fluent2DescriptionList`](description-list.md) for the facts of one item.
- [`Fluent2ListItem`](list-row.md) for items with one or two facts.

## How it is made

`Fluent2Table(…)`

- `required List<Fluent2TableColumn> columns`: The columns, in order.
- `required List<Fluent2TableRow> rows`: The rows, in order.
- `int? sortColumn`: The index of the column by which the rows are sorted, marked with an arrow.
- `Fluent2SortDirection sortDirection = Fluent2SortDirection.ascending`: The direction of the arrow.
- `ValueChanged<int>? onSort`: Called with the index of a `Fluent2TableColumn.sortable` column when its heading is pressed.
- `Set<int>? selected`: The indexes of the selected rows.
- `ValueChanged<Set<int>>? onSelectionChanged`: Called with the new selection; null disables the check boxes.
- `Fluent2TableSize size = Fluent2TableSize.medium`: The height of the rows.
- `Fluent2TableSelectionAppearance selectionAppearance = Fluent2TableSelectionAppearance.neutral`: The colour of a selected row.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`Fluent2SortDirection`: `ascending`, `descending`

`Fluent2TableCell(text, …)`: A cell of a `Fluent2TableRow`.

- `String text`: The text.
- `Widget? child`: Shown instead of `text`, which still names it for a screen reader.
- `String? description`: A small line below the text.
- `Widget? media`: An icon or an avatar before the text.
- `bool primary = false`: Whether it is the main cell of the row, with bold text.

`Fluent2TableColumn(label, …)`: A column of a `Fluent2Table`.

- `String label`: The heading.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `double? width`: A fixed width; when null, the column takes a share of the space by `flex`.
- `int flex = 1`: The share of the free space, without a `width`.
- `double minWidth = 96`: The least width, without a `width`.
- `bool numeric = false`: Whether it holds numbers, which are aligned at the end.
- `bool sortable = false`: Whether a press on the heading calls `Fluent2Table.onSort`.

`Fluent2TableRow(…)`: A row of a `Fluent2Table`.

- `required List<Fluent2TableCell> cells`: The cells, one for each column.
- `VoidCallback? onPressed`: Called when the row is pressed.
- `String? semanticLabel`: The name for a screen reader; when null, the text of the cells.

`Fluent2TableSelectionAppearance`: `neutral`, `brand`

`Fluent2TableSize`: `extraSmall`, `small`, `medium`

Used with it: [`Fluent2Button`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Fluent2Table(
            columns: const [
              Fluent2TableColumn('Item', minWidth: 72),
              Fluent2TableColumn('Cost', minWidth: 60, numeric: true),
            ],
            rows: [
              Fluent2TableRow(
                cells: [
                  const Fluent2TableCell('Paper'),
                  Fluent2TableCell(doubleOrder ? '£8' : '£4'),
                ],
              ),
              Fluent2TableRow(
                cells: [
                  const Fluent2TableCell('Ink'),
                  Fluent2TableCell(doubleOrder ? '£14' : '£7'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
