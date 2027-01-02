# Card: `MacOs9Card`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`MacOs9ListTile`](list-row.md) for many items of the same kind.
- [`MacOs9List`](grouped-list.md) for settings and other rows that belong together.
- [`MacOs9Stat`](stat-tile.md) for a single figure.

## How it is made

`MacOs9Card(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? icon`: A picture before the title, 16 pixels large.
- `required Widget child`: The content.

Used with it: [`MacOs9Button`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      child: MacOs9Card(
        title: const Text('Route note'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            MacOs9Button(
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
