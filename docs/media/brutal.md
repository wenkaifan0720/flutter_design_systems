# Media with fallback in Brutalism

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/brutal.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/brutal.md) for a whole part of the page that is still loading.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Resize a missing cover

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
              child: BrutalMedia(
                image: null,
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            BrutalButton(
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
  const BrutalApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: Supplies the photo when one is available. The component uses its fallback otherwise.
- `semanticLabel`: What the picture shows, for a screen reader.
- `aspectRatio`: Width over height.
- `fit`: How the picture fills the frame.
- `style`: Its style, over BrutalThemeData.mediaStyle.

API: [BrutalMedia](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
