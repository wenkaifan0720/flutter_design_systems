# Avatar: `FrostedAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`FrostedAvatarGroup`](avatar-group.md) for several people.
- [`FrostedMedia`](media.md) for a picture of anything else.

## How it is made

`FrostedAvatar(initials, …)`

- `String initials`: The letters displayed when an image is unavailable.
- `ImageProvider<Object>? image`: The image to show when available.
- `FrostedAvatarSize size = FrostedAvatarSize.regular`: Sets the avatar’s size.
- `String? name`: The person identified by this avatar.
- `VoidCallback? onPressed`: Makes the avatar a link.
- `bool selected = false`: A ring of white and text colour round it: the person chosen.
- `bool dimmed = false`: Drawn at the quieter share: a person not chosen.
- `FocusNode? focusNode`: {@template frosted.focusNode} The node that holds this part's keyboard focus; null keeps one of its own.
- `bool autofocus = false`: {@template frosted.autofocus} Whether this part takes keyboard focus when first shown. {@endtemplate}

## Its pieces

`FrostedAvatarSize`: `regular`, `small`, `large`, `extraLarge`

Used with it: [`FrostedButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedAvatar(ana ? 'AL' : 'JR', name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => ana = !ana),
            child: Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
