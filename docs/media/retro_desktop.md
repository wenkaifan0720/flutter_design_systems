# Media with fallback in Retro Desktop

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/retro_desktop.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/retro_desktop.md) for a whole part of the page that is still loading.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Resize a missing cover

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 156,
              child: RetroDesktopMedia(
                semanticLabel: 'Route guide cover',
                aspect: square ? 1.0 : 16 / 9,
              ),
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(square ? 'Wide cover' : 'Square cover'),
              onPressed: () => setState(() => square = !square),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `style`: Overrides the component’s themed appearance for this instance.
- `image`: The picture, such as an AssetImage or a NetworkImage; null shows the placeholder alone.
- `aspect`: The width-to-height ratio of the content.
- `semanticLabel`: The visible or accessible name of this part.
- `fit`: How the image fits inside its frame.
- `width`: Sets the width of the media frame.
- `bare`: Draws the image without its usual frame.

API: [RetroDesktopMedia](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
