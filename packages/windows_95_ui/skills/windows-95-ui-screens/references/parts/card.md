# Card: `Win95Card`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`Win95ListTile`](list-row.md) for many items of the same kind.
- [`Win95List`](grouped-list.md) for settings and other rows that belong together.
- [`Win95Stat`](stat-tile.md) for a single figure.

## How it is made

`Win95Card(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? icon`: A picture before the title, 16 pixels large.
- `Widget? trailing`: A short text at the end of the title bar, such as a time.
- `required Widget child`: The content.

Used with it: [`Win95Button`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      child: Win95Card(
        title: const Text('Route note'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            Win95Button(
              onPressed: () => setState(() => pinned = !pinned),
              child: Text(pinned ? 'Unpin' : 'Pin'),
            ),
          ],
        ),
      ),
    ),
  );
}
```
