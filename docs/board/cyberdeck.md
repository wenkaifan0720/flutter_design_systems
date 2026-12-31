# Board in Cyberpunk

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/cyberdeck.md) for one list in its own order.
- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/cyberdeck.md) for records people sort and compare.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Move a card

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    child: CyberdeckBoard<Task>(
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
  const CyberdeckApp(
    home: Center(child: MoveCard()),
  ),
);
```

## Parameters

- `columns`: The columns with their cards.
- `itemBuilder`: Builds what is on a card.
- `labelOf`: The name of a card, for a screen reader.
- `onMove`: Called with the card, the column and the place it was moved to; null: cards can't be moved.
- `canMove`: Whether a card may be moved to a place; null allows all.
- `keyOf`: What identifies a card; null takes the item itself.
- `onActivate`: Called when a card is pressed; null: a press does nothing.
- `columnWidth`: The width of a column where they don't all fit.

API: [CyberdeckBoard](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckBoard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes to one card in each column and the arrow keys move between cards. Space picks a card up, the arrow keys move it, Space puts it down and Escape puts it back.
- **Touch.** Hold a card for a moment to pick it up. A swipe scrolls the column or the board.
- **Screen readers.** Each card says its place in the column and offers its moves as actions. Every step of a move is read out.
- **Direction and type.** In right-to-left text the first column stands at the right. Cards grow with larger text.
