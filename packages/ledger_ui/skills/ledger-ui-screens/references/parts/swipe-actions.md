# Swipe actions: `LedgerSwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`LedgerActionSheet.show`](action-sheet.md) for more commands, or longer names.
- [`LedgerMenuAnchor`](menu.md) for commands behind a button people can see.

## How it is made

`LedgerSwipeActions(…)`

- `required Widget child`: The row.
- `List<LedgerSwipeAction> leading = const []`: The buttons at the start.
- `List<LedgerSwipeAction> trailing = const []`: The buttons at the end.
- `bool initiallyOpen = false`: Whether the row begins open, to show that it can be swiped.

## Its pieces

`LedgerSwipeAction(label, …)`: A button behind a row of `LedgerSwipeActions`.

- `String label`: Its label.
- `required VoidCallback onPressed`: Called when pressed; the row closes by itself.
- `Widget? icon`: The icon above the label.
- `LedgerSwipeTone tone = LedgerSwipeTone.plain`: What it does, which sets its colour.

Used with it: [`LedgerButton`](button.md), [`LedgerRow`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        ? LedgerButton(
            Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : LedgerSwipeActions(
            trailing: [
              LedgerSwipeAction(
                'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: LedgerRow(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
