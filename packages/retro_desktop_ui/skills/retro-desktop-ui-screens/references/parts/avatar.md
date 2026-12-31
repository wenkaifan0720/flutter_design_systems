# Avatar: `RetroDesktopAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`RetroDesktopAvatarGroup`](avatar-group.md) for several people.
- [`RetroDesktopMedia`](media.md) for a picture of anything else.

## How it is made

`RetroDesktopAvatar(initials, …)`

- `String initials`: The initials, shown without an image or if it can't be loaded.
- `ImageProvider<Object>? image`: The image; null shows the `initials`.
- `double size = 40`: Its width and height.
- `bool selected = false`: Whether it is selected.
- `String? name`: The name for a screen reader; null reads the `initials`.

Has to be true: `size > 0`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
      child: RetroDesktopSurface(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopAvatar(ana ? 'AL' : 'JR', name: name),
            const SizedBox(height: 12),
            Text(name),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text('Switch reviewer'),
              onPressed: () => setState(() => ana = !ana),
            ),
          ],
        ),
      ),
    );
  }
}
```
