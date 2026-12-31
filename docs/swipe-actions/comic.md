# Swipe actions in Comic

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/comic.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/comic.md) for commands behind a button people can see.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Archive a note

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ? ComicButton(
            child: Text('Restore note'),
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
          )
        : ComicSwipeActions(
            endActions: [
              RawSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: ComicListTile(
              title: Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              semanticLabel: read ? 'Route note, read' : 'Route note, unread',
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row.
- `startActions`: The actions at the start of the row, with the outermost first.
- `endActions`: The actions at the end of the row, with the outermost first.
- `actionExtent`: The least width of an action, in logical pixels.
- `fullSwipe`: Whether a long swipe runs the outermost action.
- `onOpenChanged`: Called with true when it opens and false when it closes.
- `initiallyOpen`: Whether the actions show at first, as a hint that the row can be swiped.

API: [ComicSwipeActions](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the arrow key towards the start of the line opens the actions at its end, and the focus goes to the first. Escape closes them.
- **Screen readers.** In most design systems the row offers each action by its name, without a swipe; on the web each is a button after the row.
- **Direction and type.** The actions at the end of the row come with a swipe to the left, in right-to-left text to the right.
