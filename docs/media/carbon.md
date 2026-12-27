# Media with fallback in IBM Carbon

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/carbon.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/carbon.md) for a whole part of the page that is still loading.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Resize a missing cover

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
              child: CarbonMedia(
                image: null,
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            CarbonButton(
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
  const CarbonApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: The picture; null (not chosen or not loaded yet) shows a picture icon in the frame, named `semanticLabel` all the same.
- `semanticLabel`: What it shows, for a screen reader.
- `aspectRatio`: Its width over its height.
- `fit`: How the picture fills the frame.
- `style`: Overrides, over `CarbonThemeData.mediaStyle`: its fill (`RawStyle.backgroundColor`), its frame's line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`; the picture is cut to it, its corners less the space between), `RawStyle.shadows`, the padding round the picture (`RawStyle.padding`), the icon shown with no picture (`RawStyle.iconColor`, `RawStyle.iconSize`) and its size.

API: [CarbonMedia](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
