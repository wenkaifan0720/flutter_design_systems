# Media with fallback in Comic

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/comic.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/comic.md) for a whole part of the page that is still loading.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Resize a missing cover

```dart
import 'package:comic_ui/comic_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});
  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool square = false;
  @override
  Widget build(BuildContext context) {
    final aspect = square ? 1.0 : 16 / 9;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 156,
              child: ComicMedia(
                semanticLabel: 'Route guide cover',
                aspect: aspect,
              ),
            ),
            const SizedBox(height: 12),
            ComicButton(
              child: Text(square ? 'Wide cover' : 'Square cover'),
              onPressed: () => setState(() => square = !square),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const ComicApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: The picture, such as an AssetImage or a NetworkImage; null shows the placeholder alone.
- `aspect`: The width divided by the height of the picture.
- `semanticLabel`: Describes the picture to a screen reader.
- `fit`: How the image or drawing fits its allocated bounds.
- `width`: Sets the width of the media frame.
- `bare`: Draws the image without its usual frame.

API: [ComicMedia](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
