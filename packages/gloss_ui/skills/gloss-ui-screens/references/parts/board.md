# Board: `GlossBoard`

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [`GlossReorderableList`](reorderable-list.md) for one list in its own order.
- [`GlossDataTable`](data-table.md) for records people sort and compare.

## How it is made

`GlossBoard<T>(…)`

- `required List<RawBoardColumn<T>> columns`: The columns, in reading order.
- `required String Function(T) labelOf`: A card's name, for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds a card's content.
- `ValueChanged<RawBoardMove<T>>? onMove`: Called with a card's new place; null makes the board read-only.
- `bool Function(RawBoardMove<T>)? canMove`: Whether a card can go to a place; anywhere when null.
- `Object Function(T)? keyOf`: A card's key, unique on the board; the card itself when null.
- `ValueChanged<T>? onActivate`: Called when a card is pressed or opened with Enter.
- `double columnWidth = 248`: The width of a column where they don't all fit; where they do, they share the board's width.
- `EdgeInsets padding = EdgeInsets.zero`: The padding round the columns, inside the scroll view.
- `ScrollController? controller`: Scrolls the board sideways.
- `String? semanticLabel`: The board's name for a screen reader.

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
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossBoard<Task>(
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
