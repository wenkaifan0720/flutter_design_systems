# Avatar: `PixelAvatar`

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [`PixelAvatarGroup`](avatar-group.md) for several people.
- [`PixelMedia`](media.md) for a picture of anything else.

## How it is made

`PixelAvatar(…)`

- `String? initials`: One or two letters.
- `Widget? child`: The picture, which fills the circle.
- `int size = 20`: The width and height in art pixels.
- `int tone = 0`: The colour, as a number: 0 is the main colour, then come those of information, success, warning and danger.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `initials != null || child != null`.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Switch reviewers

Switch between Ana Lee and Jo Ray. Compare the initials on the avatar with the full name beneath it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelAvatar(
            initials: ana ? 'AL' : 'JR',
            tone: ana ? 0 : 1,
            semanticLabel: name,
          ),
          const PixelGapY(6),
          Text(name),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => ana = !ana),
            child: const Text('Switch reviewer'),
          ),
        ],
      ),
    );
  }
}
```
