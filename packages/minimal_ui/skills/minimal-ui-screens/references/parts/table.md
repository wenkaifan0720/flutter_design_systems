# Table: `MinimalTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`MinimalDataTable`](data-table.md) for rows people sort.
- [`MinimalDescriptionList`](description-list.md) for the facts of one item.
- [`MinimalListTile`](list-row.md) for items with one or two facts.

## How it is made

`MinimalTable(…)`

- `required List<MinimalColumn> columns`: The columns.
- `required List<MinimalTableRow> rows`: The rows.
- `ValueChanged<int>? onRowPressed`: Called with the index of the row that is pressed; null for rows that can't be pressed.
- `int? sortColumn`: The index of the column the rows are sorted by, which gets an arrow.
- `bool sortAscending = true`: Whether they are sorted from low to high.
- `void Function(int, bool)? onSort`: Called with the index of the column whose label is pressed, and whether to sort from low to high; null for a table that can't be sorted.
- `Widget? emptyLabel`: Shown when there are no rows; `MinimalLocalizations.noRows` when null.
- `double? minWidth`: The least width of the table; where there is less room it scrolls sideways.

`MinimalTable.sliver(…)`: A table for a `CustomScrollView`, whose header stays at the top while its rows scroll.

## Its pieces

`MinimalCell(text, …)`: A cell of a `MinimalTableRow`: a text, a status badge or any widget.

- `String text`: The text.
- `bool strong = false`: Whether the text stands out, for the name of the row.
- `MinimalTone? tone`: What the value means, which gives it its colour.

`MinimalCell.badge(…)`: A `MinimalStatusBadge` labelled `text`. Without `strong`.

`MinimalCell.widget(…)`: Any widget. Also takes `Widget child`. Without `text`, `strong`, `tone`.

`MinimalColumn(label, …)`: A column of a `MinimalTable`.

- `String label`: Its label, shown in capitals.
- `double? width`: Its width.
- `int flex = 1`: Its share of the width that is left over, without a `width`.
- `bool numeric = false`: Whether it holds numbers: in Geist Mono, at the end.
- `bool mono = false`: Whether it holds ids or codes: in Geist Mono, in grey.
- `bool sortable = false`: Whether pressing its label calls `MinimalTable.onSort`.
- `bool? alignEnd`: Whether its cells stand at the end.

Has to be true: `width == null || width > 0`.

`MinimalTableRow(cells, …)`: A row of a `MinimalTable`, with a cell for each column.

- `List<MinimalCell> cells`: The cells, one for each column.
- `bool faded = false`: Whether it is paler, for something that is done or closed.
- `bool selected = false`: Whether it is selected.
- `VoidCallback? onPressed`: Called when pressed; null calls `MinimalTable.onRowPressed`.
- `String? semanticLabel`: What a screen reader reads for the row; null reads its cells.

Used with it: [`MinimalButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalTable(
            columns: const [
              MinimalColumn('Item'),
              MinimalColumn('Cost', numeric: true),
            ],
            rows: [
              MinimalTableRow([
                const MinimalCell('Paper'),
                MinimalCell(doubleOrder ? '£8' : '£4'),
              ]),
              MinimalTableRow([
                const MinimalCell('Ink'),
                MinimalCell(doubleOrder ? '£14' : '£7'),
              ]),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
