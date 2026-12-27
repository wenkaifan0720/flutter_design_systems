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
- `startActions`: The commands behind its start edge.
- `endActions`: The commands behind its end edge.
- `actionExtent`: Each command's width.
- `fullSwipe`: Whether a slide all the way runs the first command.
- `onOpenChanged`: Told when the commands show and hide.
- `initiallyOpen`: Whether the end commands show from the start.

API: [ComicSwipeActions](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
