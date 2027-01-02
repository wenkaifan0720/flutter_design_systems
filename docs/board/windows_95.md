# Board in Windows 95

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/windows_95.md) for one list in its own order.
- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/windows_95.md) for records people sort and compare.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Move a card

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
    child: Win95Board<Task>(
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

void main() => runApp(
  const Win95App(
    home: Center(child: MoveCard()),
  ),
);
```

## Parameters

- `columns`: The columns with their cards.
- `labelOf`: What a screen reader calls a card.
- `itemBuilder`: Builds the content of a card.
- `onMove`: Called when the user moves a card.
- `canMove`: Whether a card may be moved to a place.
- `keyOf`: What tells an item from the others, if it isn't the item itself.
- `onActivate`: Called when the user presses a card.
- `columnWidth`: The width of a column; null is 200, and 240 for a finger.
- `padding`: The room round the columns.
- `controller`: The scroll position, from side to side.
- `semanticLabel`: What a screen reader calls the board.

API: [Win95Board](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Board-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes to one card in each column and the arrow keys move between cards. Space picks a card up, the arrow keys move it, Space puts it down and Escape puts it back.
- **Touch.** Hold a card for a moment to pick it up. A swipe scrolls the column or the board.
- **Screen readers.** Each card says its place in the column and offers its moves as actions. Every step of a move is read out.
- **Direction and type.** In right-to-left text the first column is at the right. Cards grow with larger text.
