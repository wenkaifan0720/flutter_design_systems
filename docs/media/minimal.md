# Media with fallback in Minimal

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/minimal.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/minimal.md) for a whole part of the page that is still loading.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Resize a missing cover

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
              child: MinimalMedia(
                const MinimalPlaceholderImage(MinimalMediaKind.travel, 1),
                width: 156,
                height: 156 / aspect,
                semanticLabel: 'Route guide cover',
              ),
            ),
            const SizedBox(height: 12),
            MinimalButton(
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
  const MinimalApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `src`: The placeholder picture shown while the photo loads, if it fails, or when there is none; null shows a quiet abstract one.
- `width`: Its width; null fills the available width.
- `height`: Sets the height of the media frame.
- `radius`: Sets the frame’s corner radius.
- `shape`: Chooses the outline of the component.
- `fit`: How a photograph sits in its frame. The placeholder always covers its box.
- `semanticLabel`: What the image shows, for a screen reader. Null leaves the image decorative (silent).
- `photo`: The photograph, in the photo form (MinimalMedia.photo).

API: [MinimalMedia](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
