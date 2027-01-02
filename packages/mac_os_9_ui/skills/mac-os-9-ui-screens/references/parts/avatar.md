# Avatar: `MacOs9Avatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`MacOs9AvatarGroup`](avatar-group.md) for several people.
- [`MacOs9Media`](media.md) for a picture of anything else.

## How it is made

`MacOs9Avatar(…)`

- `required String initials`: One or two letters.
- `ImageProvider<Object>? image`: The picture.
- `double size = 32`: Its width and height, with any text size.
- `String? semanticLabel`: The name for a screen reader, if it isn't written beside it.

`MacOs9Avatar.agent(…)`: An agent, as a small computer with the first of `initials` on its screen. Without `image`.

Used with it: [`MacOs9Button`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9Avatar(initials: ana ? 'AL' : 'JR', semanticLabel: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
