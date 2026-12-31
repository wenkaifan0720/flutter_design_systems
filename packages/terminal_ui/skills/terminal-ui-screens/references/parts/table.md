# Table: `TermTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`TermDataTable`](data-table.md) for rows people sort.
- [`TermDescriptionList`](description-list.md) for the facts of one item.
- [`TermListTile`](list-row.md) for items with one or two facts.

## How it is made

`TermTable(…)`

- `required List<TermColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows, with a widget for each column.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`TermColumn(…)`: A column of a `TermTable`.

- `required String label`: Its heading.
- `int? cols`: Its width in cells; null shares what is left.
- `bool numeric = false`: Whether it has numbers, which are aligned at the end.

Used with it: [`TermButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 700),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TermTable(
            semanticLabel: 'Costs',
            columns: const [
              TermColumn(label: 'Item', cols: 9),
              TermColumn(label: 'Cost', cols: 6, numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
