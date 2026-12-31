# Avatar in Pixel

An avatar stands for a person, with a photo or initials.

**Use it** beside a name, or where there is no room for one.

**Use instead:**

- [Avatar group](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar-group/pixel_art.md) for several people.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/pixel_art.md) for a picture of anything else.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Switch reviewers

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

void main() => runApp(
  const PixelApp(
    home: Center(child: SwitchReviewer()),
  ),
);
```

## Parameters

- `initials`: One or two letters.
- `child`: The picture, which fills the circle.
- `semanticLabel`: The name for a screen reader.
- `size`: The width and height in art pixels.
- `tone`: The colour, as a number: 0 is the main colour, then come those of information, success, warning and danger.
- `style`: Its style, over `PixelThemeData.avatarStyle`.

API: [PixelAvatar](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelAvatar-class.html)

## Shared behaviour

- **Keyboard and focus.** An avatar takes no focus. Put one that opens something in a button.
- **Screen readers.** Give it the person’s name: a picture says nothing by itself, and initials say little.
- **Direction and type.** Initials keep the order they are written in, in right-to-left text too.
