# Media with fallback in Studio

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/studio.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/studio.md) for a whole part of the page that is still loading.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Resize a missing cover

```dart
import 'package:studio_ui/studio_ui.dart';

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
              child: StudioMedia(
                image: null,
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            StudioButton(
              Text(square ? 'Wide cover' : 'Square cover'),
              onPressed: () => setState(() => square = !square),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const StudioApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `semanticLabel`: What the picture shows, for a screen reader.
- `aspectRatio`: The window's shape.
- `fit`: How the picture fills it.

API: [StudioMedia](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
