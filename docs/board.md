# Board

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list.md) for one list in its own order.
- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table.md) for records people sort and compare.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/cupertino.md).

## Move a card

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    child: ApplianceBoard<Task>(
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
  const ApplianceApp(
    home: Center(child: MoveCard()),
  ),
);
```

## Parameters

- `columns`: The columns with their cards.
- `itemBuilder`: Builds what stands on a card.
- `labelOf`: A card’s name for a screen reader.
- `onMove`: Receives a card, where it was and where it goes. Your code moves it.
- `canMove`: Whether a card may go to a place.
- `keyOf`: Provides a stable identity for a card whose content changes.
- `onActivate`: Runs when the reader opens a card.
- `columnWidth`: A column’s width.

API: [ApplianceBoard](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceBoard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes to one card in each column and the arrow keys move between cards. Space picks a card up, the arrow keys move it, Space puts it down and Escape puts it back.
- **Touch.** Hold a card for a moment to pick it up. A swipe scrolls the column or the board.
- **Screen readers.** Each card says its place in the column and offers its moves as actions. Every step of a move is read out.
- **Direction and type.** In RTL the first column stands at the right. Cards grow with larger text.
