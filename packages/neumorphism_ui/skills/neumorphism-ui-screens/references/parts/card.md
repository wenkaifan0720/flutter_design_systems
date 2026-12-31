# Card: `NeumorphicCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`NeumorphicListTile`](list-row.md) for many items of the same kind.
- [`NeumorphicListSection`](grouped-list.md) for settings and other rows that belong together.
- [`NeumorphicStatTile`](stat-tile.md) for a single figure.

## How it is made

`NeumorphicCard(…)`

- `Widget? title`: The title.
- `Widget? subtitle`: A second text at the end of the line, or below the title if there is no space.
- `Widget? trailing`: A widget at the end of the title's line, such as a button.
- `double gap = 18`: The space between the `children`.
- `List<Widget> children = const []`: The content, from top to bottom.
- `NeumorphicMerge? merge`: How it is drawn on another surface: as one piece with it, or as on the page.

Has to be true: `gap >= 0`.

## Its pieces

`NeumorphicMerge`: `merge`, `separate`

Used with it: [`NeumorphicButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: NeumorphicCard(
        title: Text('Route note'),
        children: [
          const Text('Meet at the west entrance.'),
          NeumorphicButton(
            child: Text(pinned ? 'Unpin' : 'Pin'),
            onPressed: () => setState(() => pinned = !pinned),
          ),
        ],
      ),
    ),
  );
}
```
