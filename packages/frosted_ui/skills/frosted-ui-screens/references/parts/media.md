# Media with fallback: `FrostedMedia`

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [`FrostedAvatar`](avatar.md) for a person.
- [`FrostedSkeleton`](skeleton.md) for a whole part of the page that is still loading.

## How it is made

`FrostedMedia(…)`

- `ImageProvider<Object>? image`: The image to show when available.
- `String seed = ''`: A stable value for the fallback image treatment.
- `double? aspect`: The ratio of width to height.
- `double? radius`: The corners; null takes 14, a tile's inner pane.
- `BoxFit fit = BoxFit.cover`: Controls how the image fills the available space.
- `String? label`: Describes the media to a screen reader.
- `Widget? child`: A part laid over the picture, in the night's text colour.

Used with it: [`FrostedButton`](button.md).

## Resize a missing cover

A route guide has no cover image. Switch between a wide and a square frame to see how the look draws its fallback at each size.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});
  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool square = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 156,
            child: FrostedMedia(
              seed: 'Route guide',
              label: 'Route guide cover',
              aspect: square ? 1.0 : 16 / 9,
            ),
          ),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => square = !square),
            child: Text(square ? 'Wide cover' : 'Square cover'),
          ),
        ],
      ),
    ),
  );
}
```
