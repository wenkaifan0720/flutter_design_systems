# Swipe actions: `GlassSwipeRow`

Swipe actions are commands that appear when a row is pulled aside.

**Use them** on a phone, for one or two quick commands, such as archiving a message.

**Use instead:**

- [`GlassConfirmationDialog`](action-sheet.md) for more commands, or longer names.
- [`GlassMenu`](menu.md) for commands behind a button people can see.

## How it is made

`GlassSwipeRow(…)`

- `required Widget child`: The row's content, which slides aside on its card.
- `List<GlassSwipeAction> startActions = const []`: The actions a swipe toward the end shows, the first at the edge.
- `List<GlassSwipeAction> endActions = const []`: The actions a swipe toward the start shows, the first at the edge.
- `bool fullSwipe = true`: Whether a swipe across most of the row runs the action at its edge, as SwiftUI's `allowsFullSwipe`: from .54 of its width on, or from a little past the actions where several take more than that.
- `RawSwipeActionsController? controller`: Opens and closes it from outside.
- `ValueChanged<bool>? onOpenChanged`: Called when a side opens and when the row closes.
- `ValueChanged<bool>? onSwipeChanged`: Called with true when the row turns into its card and with false when it is back at rest: a list of your own hides the lines beside it meanwhile, as a `GlassListSection` does itself.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassSwipeAction(…)`: An action behind a `GlassSwipeRow`: a capsule of `color` with `icon` on it in white and `label` under it, as iOS shows a swipe action.

- `required String label`: Its name, under the capsule; a screen reader offers it on the row.
- `required Widget icon`: The symbol on the capsule, mostly an `Icon`: white, 20 points on a capsule of the usual size.
- `required VoidCallback onPressed`: What it does.
- `Color? color`: The capsule's colour.
- `bool isDestructiveAction = false`: Whether it deletes or does something else that cannot be undone: red when `color` is null, and a full swipe slides the row away before it runs.

`RawSwipeActionsController()`: Opens and closes a `RawSwipeActions` from outside, and tells whether it is open.

Used with it: [`GlassButton`](button.md), [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md), [`GlassListSection`](grouped-list.md).

## Archive a note

Swipe the row Route note to the left, or in right-to-left text to the right, and Archive shows. Archive the note, then bring it back with Restore note.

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
```
