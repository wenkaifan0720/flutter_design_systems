# Swipe actions in Nothing OS

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/nothing.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/nothing.md) for commands behind a button people can see.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Archive a note

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        ? NothingButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : NothingSwipeActions(
            endActions: [
              NothingSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: NothingListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row.
- `startActions`: The actions at the start, from the edge of the row.
- `endActions`: The actions at the end, from the edge of the row.
- `fullSwipe`: Whether a long swipe calls the outermost action.
- `controller`: Opens and closes it from outside.
- `onOpenChanged`: Called with whether it is open now.

API: [NothingSwipeActions](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the arrow key towards the start of the line opens the actions at its end, and the focus goes to the first. Escape closes them.
- **Screen readers.** In most design systems the row offers each action by its name, without a swipe; on the web each is a button after the row.
- **Direction and type.** The actions at the end of the row come with a swipe to the left, in right-to-left text to the right.
