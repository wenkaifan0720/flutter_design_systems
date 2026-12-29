# Swipe actions in Hologram

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hologram.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hologram.md) for commands behind a button people can see.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Archive a note

With the row focused, Left shows the end's actions and focuses the first, Right the start's (mirrored right to left); Escape closes them and puts focus back on the row.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        ? HologramButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : HologramSwipeActions(
            endActions: [
              HologramSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: HologramListRow(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row.
- `startActions`: Actions behind the reading start, each a `HologramSwipeAction`.
- `endActions`: Actions behind the reading end, each a `HologramSwipeAction`.
- `actionExtent`: Each action's width.
- `fullSwipe`: Whether a swipe past most of the row runs the outermost action.
- `onOpenChanged`: Called as the row opens and closes.
- `controller`: Opens and closes it from outside.
- `style`: Overrides, over `HologramThemeData.swipeActionsStyle`, for each state: the keys' light (`sideColor`), their words (`foregroundColor`, `textStyle`) and corners (`borderRadius`).

API: [HologramSwipeActions](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the arrow key towards the start of the line opens the actions at its end, and the focus goes to the first. Escape closes them.
- **Screen readers.** The row offers each action by its name, without a swipe. On the web each is a button after the row.
- **Direction and type.** The actions at the end of the row come with a swipe to the left, in right-to-left text to the right.
