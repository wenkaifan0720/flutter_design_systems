# Media with fallback in Neumorphism

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/neumorphism.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/neumorphism.md) for a whole part of the page that is still loading.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Resize a missing cover

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
              child: NeumorphicMedia(
                aspect: aspect,
                semanticLabel: 'Route guide cover',
                glyph: Icon(NeumorphicGlyphs.bookOpen),
              ),
            ),
            const SizedBox(height: 12),
            NeumorphicButton(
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
  const NeumorphicApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: The picture, such as an AssetImage or a NetworkImage. child takes precedence when both are given.
- `child`: Custom picture content, using the same frame as a photo.
- `glyph`: The piece's sign, drawn in place of a photograph.
- `aspect`: The width divided by the height of the media or placeholder.
- `semanticLabel`: The text identifying this item or control.
- `fit`: How the image is fitted into its allotted area.
- `alignment`: Which part of the image remains visible when cropped.
- `width`: Sets the width of the media frame.

API: [NeumorphicMedia](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
