# Media with fallback in Hologram

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/hologram.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/hologram.md) for a whole part of the page that is still loading.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Resize a missing cover

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
            child: HologramMedia(
              semanticLabel: 'Route guide cover',
              aspectRatio: square ? 1 : 16 / 9,
            ),
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => square = !square),
            child: Text(square ? 'Wide cover' : 'Square cover'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `child`: The picture; a projected placeholder while it is null or loading.
- `aspectRatio`: Its width over its height; the child's own when null.
- `caption`: Words under it.
- `placeholderIcon`: The placeholder's glyph.
- `semanticLabel`: What a screen reader hears of the picture.
- `style`: Overrides, over `HologramThemeData.mediaStyle`.

API: [HologramMedia](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
