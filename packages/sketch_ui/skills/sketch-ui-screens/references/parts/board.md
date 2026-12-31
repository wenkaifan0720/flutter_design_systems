# Board: `SketchBoard`

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [`SketchReorderableList`](reorderable-list.md) for one list in its own order.
- [`SketchDataTable`](data-table.md) for records people sort and compare.

## How it is made

`SketchBoard<T>(…)`

- `required List<RawBoardColumn<T>> columns`: The columns, in order.
- `required String Function(T) labelOf`: The name of a card, for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds the content of a card.
- `ValueChanged<RawBoardMove<T>>? onMove`: Called with the move the user made; null keeps the cards in their places.
- `bool Function(RawBoardMove<T>)? canMove`: Whether a card can go to a place; null allows all.
- `Object Function(T)? keyOf`: The key of a card, which no other card on the board has; null uses the card itself.
- `ValueChanged<T>? onActivate`: Called when a card is pressed, or Enter with the focus on it; null does nothing.
- `double columnWidth = 248`: The width of a column when they don't all fit.
- `EdgeInsets padding = const EdgeInsets.all(SketchSpacing.tight)`: The space round the columns, which scrolls with them.
- `ScrollController? controller`: The controller for scrolling sideways.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawBoardColumn<T>(…)`: A column of a `RawBoard`, with its cards.

- `required Object id`: Tells the columns apart; different for each.
- `required String label`: The heading, and the column's name for a screen reader.
- `required List<T> items`: The cards, from top to bottom.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? trailing`: Shown at the end of the heading, such as a button that adds a card; null for none.
- `Widget? top`: Shown above the first card, such as a field for a new card; null for none.

`RawBoardMove<T>(…)`: The move of a card in a `RawBoard`: remove `item` at `from`, then insert it at `to`.

- `required T item`: The card.
- `required RawBoardPlace from`: Where the card is now.
- `required RawBoardPlace to`: Where the card goes, counted without the card itself: the index for `List.insert` after `List.removeAt`.

## Move a card

Drag a card within its column or to the next one. The counts change with it. At phone width the board scrolls sideways and stops at each column.

```dart
import 'package:sketch_ui/sketch_ui.dart';

typedef Task = ({String title, String due, int notes});

class MoveCard extends StatefulWidget {
  const MoveCard({super.key});
  @override
  State<MoveCard> createState() => _MoveCardState();
}

class _MoveCardState extends State<MoveCard> {
  final columns = <String, List<Task>>{
    'To do': [
      (title: 'Order the paper', due: 'Dec 27', notes: 5),
      (title: 'Choose a cover', due: 'Jan 4', notes: 2),
    ],
    'Doing': [(title: 'Check the proofs', due: 'Dec 30', notes: 3)],
    'Done': [(title: 'Ask the printer', due: 'Dec 22', notes: 1)],
  };

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(320),
    child: SketchBoard<Task>(
      columns: [
        for (final MapEntry(:key, :value) in columns.entries)
          RawBoardColumn(id: key, label: key, items: value),
      ],
      labelOf: (task) => task.title,
      onMove: (move) => setState(() {
        columns[move.from.column]!.remove(move.item);
        columns[move.to.column]!.insert(move.to.index, move.item);
      }),
      itemBuilder: (context, task) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(task.title),
          Wrap(
            spacing: 16,
            children: [Text(task.due), Text('Notes: ${task.notes}')],
          ),
        ],
      ),
    ),
  );
}
```
