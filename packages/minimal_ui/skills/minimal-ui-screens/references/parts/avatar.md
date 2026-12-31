# Avatar: `MinimalAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`MinimalAvatarGroup`](avatar-group.md) for several people.
- [`MinimalMedia`](media.md) for a picture of anything else.

## How it is made

`MinimalAvatar(name, …)`

- `String name`: The person's name: gives the initials, and is the name for a screen reader.
- `double size = 28`: Its width and height.
- `MinimalPlaceholderImage? image`: A drawn picture in place of the initials.
- `ImageProvider<Object>? photo`: A photo.

## Its pieces

`MinimalPlaceholderImage(kind, index)`: A drawn picture for a place where a photo is still missing.

- `MinimalMediaKind kind`: What it stands for.
- `int index`: Which one it is; they differ a little in their grey.

Used with it: [`MinimalButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  bool ana = true;
  @override
  Widget build(BuildContext context) {
    final name = ana ? 'Ana Lee' : 'Jo Ray';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MinimalAvatar(name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}
```
