# Avatar: `CivicAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`CivicAvatarGroup`](avatar-group.md) for several people.
- [`CivicImage`](media.md) for a picture of anything else.

## How it is made

`CivicAvatar(…)`

- `required String name`: The name, also for a screen reader.
- `ImageProvider<Object>? image`: The picture; the initials are shown when it is null, loading or can't be loaded.
- `double size = 40`: The width and height.

Has to be true: `size > 0`.

Used with it: [`CivicButton`](button.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:civic_ui/civic_ui.dart';

class SwitchReviewer extends StatefulWidget {
  const SwitchReviewer({super.key});
  @override
  State<SwitchReviewer> createState() => _SwitchReviewerState();
}

class _SwitchReviewerState extends State<SwitchReviewer> {
  String reviewer = 'Ana Lee';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      CivicAvatar(name: reviewer, size: 48),
      Text(reviewer),
      CivicButton.secondary(
        expand: false,
        onPressed: () => setState(
          () => reviewer = reviewer == 'Ana Lee' ? 'Jo Ray' : 'Ana Lee',
        ),
        child: const Text('Switch reviewer'),
      ),
    ],
  );
}
```
