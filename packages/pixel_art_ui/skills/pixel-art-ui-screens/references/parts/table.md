# Table: `PixelTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`PixelDataTable`](data-table.md) for rows people sort.
- [`PixelDescriptionList`](description-list.md) for the facts of one item.
- [`PixelListTile`](list-row.md) for items with one or two facts.

## How it is made

`PixelTable(…)`

- `required List<PixelTableColumn> columns`: The columns, in order.
- `required List<List<Widget>> rows`: The rows.
- `bool striped = false`: Whether every second row has a background.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PixelTableColumn(label, …)`: A column of a `PixelTable`.

- `String label`: Its heading.
- `int flex = 1`: Its share of the width.
- `bool numeric = false`: Whether it holds numbers, which are aligned at the end.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Compare costs

Compare the two costs. Switch between one order and two, and both change.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelTable(
            semanticLabel: 'Costs',
            columns: const [
              PixelTableColumn('Item'),
              PixelTableColumn('Cost', numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
