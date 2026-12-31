# Table: `HyperTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`HyperDataTable`](data-table.md) for rows people sort.
- [`HyperDescriptionList`](description-list.md) for the facts of one item.
- [`HyperListTile`](list-row.md) for items with one or two facts.

## How it is made

`HyperTable(…)`

- `required List<HyperTableColumn> columns`: The columns in their order.
- `required List<List<Widget>> rows`: The rows, each with a cell for every column.
- `bool striped = false`: Whether every second row has a grey background, for a wide table.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HyperTableColumn(…)`: A column of a `HyperTable`.

- `required Widget label`: The title.
- `bool numeric = false`: Whether it has numbers, which are aligned at the end.
- `double flex = 1`: Its share of the width that is left when each column has what its text needs.

Has to be true: `flex > 0`.

Used with it: [`HyperButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperTable(
            semanticLabel: 'Costs',
            columns: const [
              HyperTableColumn(label: Text('Item')),
              HyperTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          // Lines up with the text of the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: HyperButton(
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
              child: Text(doubleOrder ? 'One order' : 'Two orders'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
