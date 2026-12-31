# Reorderable list in Material 3 Expressive

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/material_expressive.md) for rows sorted by a value.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/material_expressive.md) for cards in several columns.
- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/material_expressive.md) for rows that come and go by themselves.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Order the stops

A row is dragged by its handle.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});
  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Park', 'Market', 'Pier'];
  void move(int from, int to) {
    setState(() {
      final stop = stops.removeAt(from);
      stops.insert(to, stop);
    });
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: ExpressiveReorderableListView(
        itemCount: stops.length,
        onReorder: move,
        itemBuilder: (context, i) => ExpressiveListTile(
          key: ValueKey(stops[i]),
          title: Text(stops[i]),
          subtitle: const Text('Make first'),
          onTap: () => move(i, 0),
          trailing: ExpressiveReorderHandle(index: i),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: OrderStops()),
  ),
);
```

## Parameters

- `itemCount`: How many rows there are.
- `itemBuilder`: Builds the row with this index.
- `onReorder`: Called with the old and the new index of the moved row.
- `segmented`: Whether the rows have a small space between them and round outer corners.
- `containerColor`: The background of the rows; the theme's when null.

API: [ExpressiveReorderableListView](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveReorderableListView-class.html)

## Shared behaviour

- **Keyboard and focus.** Alt with Up or Down moves the row that has the focus, and the focus stays in it.
- **Touch.** In most design systems you hold a row for a moment, then drag it. In the others you drag its handle.
- **Screen readers.** Give each row a name. In most design systems it offers Move up, Move down, Move to the start and Move to the end, and each move is read out.
- **Direction and type.** Rows grow with larger text, and the handle changes sides in right-to-left text.
