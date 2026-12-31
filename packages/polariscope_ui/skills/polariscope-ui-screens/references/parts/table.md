# Table: `PolariscopeTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`PolariscopeDataTable`](data-table.md) for rows people sort.
- [`PolariscopeDescriptionList`](description-list.md) for the facts of one item.
- [`PolariscopeListTile`](list-row.md) for items with one or two facts.

## How it is made

`PolariscopeTable(…)`

- `required List<PolariscopeTableColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows.
- `bool striped = false`: Whether every second row has a light background.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PolariscopeTableColumn(label, …)`: A column of a `PolariscopeTable`: its heading, its share of the width, and whether it has numbers.

- `String label`: The heading.
- `int flex = 1`: Its share of the width.
- `bool numeric = false`: Whether its cells line up at the end, as numbers do.

Used with it: [`PolariscopeButton`](button.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeTable(
            semanticLabel: 'Costs',
            columns: const [
              PolariscopeTableColumn('Item'),
              PolariscopeTableColumn('Cost', numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
