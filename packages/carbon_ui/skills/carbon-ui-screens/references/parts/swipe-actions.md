# Swipe actions: `CarbonSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showCarbonActionSheet`](action-sheet.md) for more commands, or longer names.
- [`CarbonMenu`](menu.md) for commands behind a button people can see.

## How it is made

`CarbonSwipeRow(…)`

- `required Widget child`: The row.
- `List<CarbonSwipeAction> startActions = const []`: The actions at the start of the row.
- `List<CarbonSwipeAction> endActions = const []`: The actions at the end of the row.

## Its pieces

`CarbonSwipeAction(…)`: An action behind a row, for a `CarbonSwipeRow`.

- `required String label`: The label.
- `required VoidCallback onPressed`: Called when pressed.
- `Widget? icon`: An icon above the label.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

Used with it: [`CarbonButton`](button.md), [`CarbonListTile`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});
  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: archived
        ? CarbonButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : CarbonSwipeRow(
            endActions: [
              CarbonSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: CarbonListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
