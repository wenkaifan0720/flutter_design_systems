# Swipe actions in Frosted Glass

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/frosted.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/frosted.md) for commands behind a button people can see.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Archive a note

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        ? FrostedButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: Text('Restore note'),
          )
        : FrostedSwipeActions(
            trailing: [
              FrostedSwipeAction(
                label: Text('Archive'),
                icon: Icon(FrostedGlyphs.file),
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: FrostedListTile(
              title: Text('Route note'),
              meta: Text(read ? 'Read' : 'Unread'),
              onPressed: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: Supplies the contents of the component.
- `leading`: Actions at the reading-start edge.
- `trailing`: Actions revealed from the reading-end edge.
- `fullSwipe`: Allows a full swipe to run the outer action.

API: [FrostedSwipeActions](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the arrow key towards the start of the line opens the actions at its end, and the focus goes to the first. Escape closes them.
- **Screen readers.** The row offers each action by its name, without a swipe. On the web each is a button after the row.
- **Direction and type.** The actions at the end of the row come with a swipe to the left, in right-to-left text to the right.
