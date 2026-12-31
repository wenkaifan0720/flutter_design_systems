# Board: `GlassBoard`

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [`GlassReorderableSection`](reorderable-list.md) for one list in its own order.
- [`GlassTable`](data-table.md) for records people sort and compare.

## How it is made

`GlassBoard<T>(…)`

- `required List<RawBoardColumn<T>> columns`: The columns with their cards.
- `required String Function(T) labelOf`: A card's name, for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds the content of a card.
- `ValueChanged<RawBoardMove<T>>? onMove`: Called with the move the user made; null: the cards stay where they are.
- `bool Function(RawBoardMove<T>)? canMove`: Whether a card may go to a place; null: anywhere.
- `Object Function(T)? keyOf`: A card's key, unique on the board; null: the card itself.
- `ValueChanged<T>? onActivate`: Called when a card is tapped, or Enter pressed on it; null: a tap does nothing.
- `List<GlassMenuItem> Function(T)? menuOf`: The rows of a card's menu; null, or a list with none: a held card is picked up at once.
- `double? columnWidth`: How wide a column is where they don't all fit; null: 307 on a phone, 225 on an iPad and 200 with a Mac's sizes.
- `EdgeInsets padding = EdgeInsets.zero`: The room round the columns, which scrolls with them.
- `ScrollController? controller`: Scrolls the board sideways.
- `String? semanticLabel`: The name for a screen reader.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `columnWidth == null || columnWidth > 0`.

## Its pieces

`GlassMenuItem(…)`: One line of a menu: something to do, a submenu of more of them, or a line between groups of rows.

- `required String label`: What the row says, and what a screen reader says; null for a divider.
- `String? subtitle`: A second line under the `label`, smaller and grey, as an iOS menu's subtitle: what the row stands for now, such as how many filters are on.
- `Widget? icon`: Comes before the `label`.
- `required VoidCallback? onPressed`: Called when the row is chosen, once the menu has begun to close.
- `bool isDestructiveAction = false`: Whether it destroys something: it is red in the iOS menu; a desktop's menu draws it as any row, as a Mac does.
- `bool? checked`: Whether it is on, for a row that toggles: a check before it, and a screen reader hears it checked.
- `MenuSerializableShortcut? shortcut`: Its keys, which a desktop's menu shows at its end ("⌘ R" on a Mac).

`GlassMenuItem.submenu(…)`: A row named `label` that opens `items`: over a phone's menu, under a heading of the same name; on a wider screen and on a desktop, beside the row. Also takes `required List<GlassMenuItem> items`. Without `onPressed`, `isDestructiveAction`, `checked`, `shortcut`.

`GlassMenuItem.divider(…)`: A line that sets the rows before it apart from the rows after it. Without `label`, `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `shortcut`.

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
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: GlassBoard<Task>(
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
