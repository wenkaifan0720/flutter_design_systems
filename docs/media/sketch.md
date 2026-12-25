# Media with fallback in Sketch

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/sketch.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/sketch.md) for a whole part of the page that is still loading.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Resize a missing cover

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
              child: SketchMedia(
                image: null,
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            SketchButton(
              onPressed: () => setState(() => square = !square),
              child: Text(square ? 'Wide cover' : 'Square cover'),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: The picture; null (not chosen or not loaded yet) shows a picture icon in the frame, named `semanticLabel` all the same.
- `semanticLabel`: What it shows, for a screen reader.
- `aspectRatio`: Its width over its height.
- `fit`: How the picture fills the frame.

API: [SketchMedia](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
