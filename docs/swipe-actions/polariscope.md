# Swipe actions in Polariscope

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/polariscope.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/polariscope.md) for commands behind a button people can see.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Archive a note

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        ? PolariscopeButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : PolariscopeSwipeActions(
            endActions: [
              PolariscopeSwipeAction(
                label: 'Archive',
                onPressed: () => setState(() => archived = true),
              ),
            ],
            child: PolariscopeListTile(
              title: const Text('Route note'),
              subtitle: Text(read ? 'Read' : 'Unread'),
              onTap: () => setState(() => read = !read),
            ),
          ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row.
- `startActions`: The actions a swipe towards the end shows, at the start.
- `endActions`: The actions a swipe towards the start shows, at the end.
- `fullSwipe`: Whether a long swipe runs the outermost action.
- `controller`: Opens and closes it from outside.
- `onOpenChanged`: Called when it opens or closes.

API: [PolariscopeSwipeActions](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeSwipeActions-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the row. Where the look supports keyboard reveal, press the arrow toward the reading start to show Archive and Escape to close it. Material 3 Expressive places an Archive note button after the row.
- **Screen readers.** Inspect the named actions on the row. Archiving replaces it with a restore button, which also identifies the result.
- **Direction and type.** Swipe toward the left in LTR and the right in RTL. Compare the revealed action at normal and large text sizes.
