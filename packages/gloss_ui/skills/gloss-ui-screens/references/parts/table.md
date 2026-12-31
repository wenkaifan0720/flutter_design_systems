# Table: `GlossTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`GlossDataTable`](data-table.md) for rows people sort.
- [`GlossDescriptionList`](description-list.md) for the facts of one item.
- [`GlossListTile`](list-row.md) for items with one or two facts.

## How it is made

`GlossTable(…)`

- `required List<GlossTableColumn> columns`: The columns.
- `required List<List<String>> rows`: The rows, each with a string for every column.
- `double minColumnWidth = 112`: The narrowest a column gets before the table scrolls.
- `Widget Function(BuildContext, List<String>, int)? cellBuilder`: Replaces the displayed cell.

## Its pieces

`GlossTableColumn(label, …)`: A column of a `GlossTable`.

- `Widget label`: Its heading.
- `bool numeric = false`: Whether it holds numbers, which are aligned at the end.
- `double flex = 1`: Its share of the width.

Used with it: [`GlossButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossTable(
            columns: const [
              GlossTableColumn(Text('Item')),
              GlossTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
