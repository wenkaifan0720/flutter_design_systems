# Media with fallback in Material 3 Expressive

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/material_expressive.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/material_expressive.md) for a whole part of the page that is still loading.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Resize a missing cover

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
              child: ExpressiveMedia(
                aspectRatio: aspect,
                semanticLabel: 'Route guide cover',
              ),
            ),
            const SizedBox(height: 12),
            ExpressiveOutlinedButton(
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
  const ExpressiveApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: The picture: an asset, a file, the network or bytes in memory, as Image.image takes it. the placeholder shows while it loads, when it fails, and when this is null.
- `aspectRatio`: Sets the ratio of frame width to height.
- `fit`: How the picture fills its box.
- `alignment`: Positions the image inside its frame.
- `corner`: The corner the box is rounded by, on the theme's corner scale.
- `placeholder`: What shows while the picture is loading or missing.
- `semanticLabel`: Describes the picture independently of its fallback.
- `style`: Stateful visual overrides for the image frame and fallback icon.
- `shape`: The library shape the picture is masked by (ExpressiveMedia.shaped).

API: [ExpressiveMedia](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
