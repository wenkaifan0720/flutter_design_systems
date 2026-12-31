# Avatar: `ComicAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`ComicAvatarGroup`](avatar-group.md) for several people.
- [`ComicMedia`](media.md) for a picture of anything else.

## How it is made

`ComicAvatar(initials, …)`

- `String initials`: The initials, usually two letters.
- `ImageProvider<Object>? image`: The picture; null shows the initials.
- `String? name`: The person's name for a screen reader; `initials` when null.
- `double size = 40`: The width and height, unless the style sets them.
- `bool selected = false`: Whether it is selected, which gives it the yellow of captions.

Has to be true: `size > 0`.

Used with it: [`ComicButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicAvatar(ana ? 'AL' : 'JR', name: name),
          const SizedBox(height: 12),
          Text(name),
          const SizedBox(height: 12),
          ComicButton(
            child: Text('Switch reviewer'),
            onPressed: () => setState(() => ana = !ana),
          ),
        ],
      ),
    );
  }
}
```
