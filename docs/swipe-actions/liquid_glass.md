# Swipe actions in Liquid Glass

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/liquid_glass.md) for more commands, or longer names.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/liquid_glass.md) for commands behind a button people can see.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Archive a note

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: SizedBox(
      height: 110,
      child: GlassList(
        children: [
          if (archived)
            Center(
              child: GlassButton(
                onPressed: () => setState(() {
                  archived = false;
                  read = false;
                }),
                child: const Text('Restore note'),
              ),
            )
          else
            GlassListSection(
              children: [
                GlassSwipeRow(
                  endActions: [
                    GlassSwipeAction(
                      label: 'Archive',
                      icon: const Icon(CupertinoIcons.archivebox_fill),
                      color: const Color(0xFF5856D6),
                      onPressed: () => setState(() => archived = true),
                    ),
                  ],
                  child: GlassListRow(
                    title: const Text('Route note'),
                    subtitle: Text(read ? 'Read' : 'Unread'),
                    onTap: () => setState(() => read = !read),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ArchiveNote()),
  ),
);
```

## Parameters

- `child`: The row's content, which slides aside on its card.
- `startActions`: The actions a swipe toward the end shows, the first at the edge.
- `endActions`: The actions a swipe toward the start shows, the first at the edge.
- `fullSwipe`: Whether a swipe across most of the row runs the action at its edge, as SwiftUI's `allowsFullSwipe`: from .54 of its width on, or from a little past the actions where several take more than that.
- `controller`: Opens and closes it from outside.
- `onOpenChanged`: Called when a side opens and when the row closes.
- `GlassSwipeAction`: An action behind the row: its label, its icon, its colour and what it does.

API: [GlassSwipeRow](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSwipeRow-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the arrow key towards the start of the line opens the actions at its end, and the focus goes to the first. Escape closes them.
- **Screen readers.** In most design systems the row offers each action by its name, without a swipe; on the web each is a button after the row.
- **Direction and type.** The actions at the end of the row come with a swipe to the left, in right-to-left text to the right.
