# Avatar: `StreamlineAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`StreamlineAvatarGroup`](avatar-group.md) for several people.
- [`StreamlineMedia`](media.md) for a picture of anything else.

## How it is made

`StreamlineAvatar(…)`

- `String? initials`: One or two letters, shown when there is no `child`.
- `Widget? child`: The picture, usually an `Image`, cut to a circle.
- `double size = 40`: The width and height.
- `String? semanticLabel`: The person's name, for a screen reader.

Has to be true: `initials != null || child != null`.

Used with it: [`StreamlineButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineAvatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
