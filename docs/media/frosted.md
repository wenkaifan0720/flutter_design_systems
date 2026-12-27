# Media with fallback in Frosted Glass

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/frosted.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/frosted.md) for a whole part of the page that is still loading.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Resize a missing cover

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

void main() => runApp(
  const FrostedApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: The image to show when available.
- `seed`: A stable value for the fallback image treatment.
- `aspect`: The ratio of width to height.
- `fit`: Controls how the image fills the available space.
- `label`: Describes the media to a screen reader.

API: [FrostedMedia](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
