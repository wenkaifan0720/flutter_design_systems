# Swipe actions in Northern Lights

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/northern_lights.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/northern_lights.md) for commands behind a button people can see.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Archive a note

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        ? AuroraButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : AuroraSwipeActions(
            endActions: [
              AuroraSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: AuroraListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row to swipe.
- `startActions`: The actions at the start of the row. They show when you swipe towards the end.
- `endActions`: The actions at the end of the row. They show when you swipe towards the start.
- `fullSwipe`: Whether a long swipe runs the outermost action at once.
- `controller`: Opens and closes the actions from your own code.
- `onOpenChanged`: Called when the actions open or close.

API: [AuroraSwipeActions](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the arrow key towards the start of the line opens the actions at its end, and the focus goes to the first. Escape closes them.
- **Screen readers.** The row offers each action by its name, without a swipe. On the web each is a button after the row.
- **Direction and type.** The actions at the end of the row come with a swipe to the left, in right-to-left text to the right.
