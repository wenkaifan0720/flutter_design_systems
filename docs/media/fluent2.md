# Media with fallback in Fluent 2

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/fluent2.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/fluent2.md) for a whole part of the page that is still loading.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Resize a missing cover

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
              child: Fluent2Image(
                width: 156,
                height: 156 / aspect,
                semanticLabel: 'Route guide cover',
              ),
            ),
            const SizedBox(height: 12),
            Fluent2Button(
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
  const Fluent2App(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `width`: Sets the width of the media frame.
- `height`: Sets the height of the media frame.
- `aspectRatio`: The box's width over its height, where one side is not given.
- `fit`: Controls how the image fits inside its frame.
- `shape`: Chooses the outline of the component.
- `bordered`: Whether a hairline frames it.
- `shadow`: Whether it is raised with a shadow.
- `block`: Takes its parent's whole width.
- `semanticLabel`: Describes the picture independently of its fallback.

API: [Fluent2Image](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Image-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
