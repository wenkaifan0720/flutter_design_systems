# Media with fallback in Cyberdeck

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/cyberdeck.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/cyberdeck.md) for a whole part of the page that is still loading.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Resize a missing cover

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
              child: CyberdeckMedia(
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            CyberdeckButton(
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
  const CyberdeckApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `semanticLabel`: Accessible description and fallback caption.
- `image`: The picture, such as an AssetImage or a NetworkImage; null shows the placeholder plate.
- `aspectRatio`: Frame aspect ratio.
- `fit`: Image fit inside the cut frame.
- `style`: Overrides, over `CyberdeckThemeData.cardStyle`.

API: [CyberdeckMedia](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
