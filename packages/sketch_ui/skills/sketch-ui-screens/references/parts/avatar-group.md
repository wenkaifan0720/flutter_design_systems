# Avatar group: `SketchAvatarGroup`

An avatar group shows several people in little room.

**Use it** for the people in a project or a call.

**Use instead:**

- [`SketchAvatar`](avatar.md) for one person.
- [`SketchListTile`](list-row.md) when people need the names.

## How it is made

`SketchAvatarGroup(…)`

- `required List<SketchAvatar> avatars`: The avatars.
- `int max = 4`: How many avatars show at most.
- `double? size`: The width and height of an avatar; null uses the style's, or else 36.

Has to be true: `max > 0`.

Used with it: [`SketchAvatar`](avatar.md), [`SketchButton`](button.md).

## Invite a reviewer

Start with Ana and Jo. Invite Kim to see how the design system fits a third reviewer, then remove Kim.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class InviteReviewer extends StatefulWidget {
  const InviteReviewer({super.key});
  @override
  State<InviteReviewer> createState() => _InviteReviewerState();
}

class _InviteReviewerState extends State<InviteReviewer> {
  bool invited = false;
  @override
  Widget build(BuildContext context) {
    final names = ['Ana Lee', 'Jo Ray', if (invited) 'Kim Yu'];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SketchAvatarGroup(
            max: 2,
            avatars: [for (final name in names) SketchAvatar(name: name)],
          ),
          const SizedBox(height: 12),
          Text(names.join(', ')),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => invited = !invited),
            child: Text(invited ? 'Remove Kim' : 'Invite Kim'),
          ),
        ],
      ),
    );
  }
}
```
