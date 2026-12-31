# Table: `ExpressiveTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`ExpressiveDataTable`](data-table.md) for rows people sort.
- [`ExpressiveDescriptionList`](description-list.md) for the facts of one item.
- [`ExpressiveListTile`](list-row.md) for items with one or two facts.

## How it is made

`ExpressiveTable(…)`

- `required List<ExpressiveTableColumn> columns`: The columns, in order.
- `required List<ExpressiveTableRow> rows`: The rows, in order.
- `String? semanticLabel`: The name for a screen reader.
- `RawWindowSizeClass stackBelow = RawWindowSizeClass.medium`: The least width of the window size for a table; when it is narrower, it is a list.

## Its pieces

`ExpressiveTableColumn(label, …)`: A column of an `ExpressiveTable`.

- `Widget label`: The heading.
- `bool numeric = false`: Whether it holds numbers, which are aligned at the end.
- `int flex = 1`: Its share of the width.

Has to be true: `flex > 0`.

`ExpressiveTableRow(cells, …)`: A row of an `ExpressiveTable`.

- `List<Object> cells`: The cells, one for each column: a `String` or a widget.
- `VoidCallback? onPressed`: Called when the row is pressed; null for a row that can't be pressed.
- `bool selected = false`: Whether it is selected.

`RawWindowSizeClass`: `compact`, `medium`, `expanded`, `large`, `extraLarge`

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveTable(
            columns: const [
              ExpressiveTableColumn(Text('Item')),
              ExpressiveTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              ExpressiveTableRow(['Paper', doubleOrder ? '£8' : '£4']),
              ExpressiveTableRow(['Ink', doubleOrder ? '£14' : '£7']),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
