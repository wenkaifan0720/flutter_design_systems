# Swipe actions: `Fluent2SwipeActions`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`showFluent2ActionSheet`](action-sheet.md) for more commands, or longer names.
- [`Fluent2Menu`](menu.md) for commands behind a button people can see.

## How it is made

`Fluent2SwipeActions(…)`

- `required Widget child`: The row.
- `List<Fluent2SwipeAction> leading = const []`: The buttons at the start, the one at the edge first.
- `List<Fluent2SwipeAction> trailing = const []`: The buttons at the end, the one at the edge first.
- `bool fullSwipe = false`: Whether a long swipe, over 60% of the row, calls the button at the edge right away.
- `bool initiallyOpen = false`: Whether the buttons show at first, to hint that the row can be swiped.

## Its pieces

`Fluent2SwipeAction(…)`: A button behind a row in `Fluent2SwipeActions`.

- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `required String label`: The label.
- `required Widget icon`: The icon.
- `required VoidCallback onPressed`: Called when the button is pressed, or by a full swipe.
- `Fluent2Tone tone = Fluent2Tone.informative`: The colour, such as `Fluent2Tone.danger` for deleting.

Used with it: [`Fluent2Button`](button.md), [`Fluent2ListItem`](list-row.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        ? Fluent2Button(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: Text('Restore note'),
          )
        : Fluent2SwipeActions(
            trailing: [
              Fluent2SwipeAction(
                label: 'Archive',
                icon: Icon(Fluent2Icons.archive),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: Fluent2ListItem(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}
```
