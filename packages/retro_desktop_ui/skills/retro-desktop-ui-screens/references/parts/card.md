# Card: `RetroDesktopCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`RetroDesktopListTile`](list-row.md) for many items of the same kind.
- [`RetroDesktopListSection`](grouped-list.md) for settings and other rows that belong together.
- [`RetroDesktopStat`](stat-tile.md) for a single figure.

## How it is made

`RetroDesktopCard(…)`

- `Widget? title`: The title.
- `Widget? child`: What is in it.
- `List<Widget>? children`: Widgets below each other, in place of `child`.

Has to be true: `child == null || children == null`.

Used with it: [`RetroDesktopButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
      child: RetroDesktopCard(
        title: Text('Route note'),
        children: [
          const Text('Meet at the west entrance.'),
          RetroDesktopButton(
            Text(pinned ? 'Unpin' : 'Pin'),
            onPressed: () => setState(() => pinned = !pinned),
          ),
        ],
      ),
    ),
  );
}
```
