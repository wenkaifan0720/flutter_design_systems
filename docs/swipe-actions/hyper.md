# Swipe actions in HyperOS

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hyper.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hyper.md) for commands behind a button people can see.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Archive a note

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        ? HyperButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : HyperListGroup(
            children: [
              HyperSwipeActions(
                endActions: [
                  HyperSwipeAction(
                    label: 'Archive',
                    onPressed: () => setState(() => archived = true),
                  ),
                ],
                child: HyperListTile(
                  title: const Text('Route note'),
                  subtitle: Text(read ? 'Read' : 'Unread'),
                  onTap: () => setState(() => read = !read),
                ),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const HyperApp(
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
- `style`: The levers for the actions: `corners` is how round they are, and `accent` colours the one a full swipe runs.

API: [HyperSwipeActions](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
