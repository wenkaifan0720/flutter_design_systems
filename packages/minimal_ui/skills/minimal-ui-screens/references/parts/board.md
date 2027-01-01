# Board: `MinimalBoard`

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [`MinimalReorderableListView`](reorderable-list.md) for one list in its own order.
- [`MinimalDataTable`](data-table.md) for records people sort and compare.

## How it is made

`MinimalBoard<T>(…)`

- `required List<RawBoardColumn<T>> columns`: The columns.
- `required String Function(T) labelOf`: The name of a card for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds the content of a card.
- `ValueChanged<RawBoardMove<T>>? onMove`: Called with the move that was made; null for cards that can't be moved.
- `bool Function(RawBoardMove<T>)? canMove`: Whether a card can go to a place; null for everywhere.
- `Object Function(T)? keyOf`: What tells the cards of the board apart, such as an id; null uses the item itself.
- `Widget? Function(BuildContext, RawDrag<T>)? feedbackBuilder`: Builds what goes along as a card is dragged, at most as large as the card.
- `ValueChanged<T>? onActivate`: Called when a card is pressed; null for cards that can't be pressed.
- `double columnWidth = 256`: The width of a column when they don't all fit.
- `EdgeInsets padding = EdgeInsets.zero`: The space around the columns, which scrolls with them.
- `ScrollController? controller`: The scroll controller for sideways; dispose it yourself.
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

`RawDrag<T>(…)`: What is dragged, as a `RawDragTarget` and `RawDragPlaces` hear of it.

- `required T taken`: The thing that was taken.
- `required List<T> items`: The things that are dragged: `taken`, or all in `RawDragArea.selected` if it is one of them, in their order there.
- `RawDragEdge? edge`: The edge that is dragged; null if the thing itself is.
- `Offset grab = Offset.zero`: From the top start corner of `taken` to where the pointer holds it, or from its bottom end corner if its end is dragged.

## Move a card

Drag a card within its column or to the next one. The counts change with it. At phone width the board scrolls sideways and stops at each column.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: MinimalBoard<Task>(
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
