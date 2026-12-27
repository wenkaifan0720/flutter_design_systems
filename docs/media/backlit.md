# Media with fallback in Backlit

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/backlit.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/backlit.md) for a whole part of the page that is still loading.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Resize a missing cover

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
              child: BacklitMedia(
                semanticLabel: 'Route guide cover',
                aspectRatio: aspect,
              ),
            ),
            const SizedBox(height: 12),
            BacklitButton(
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
  const BacklitApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `child`: The picture, usually an `Image` with `fit: BoxFit.cover`.
- `aspectRatio`: Width over height; the child's own when null.
- `caption`: Words under the frame.
- `placeholderIcon`: Shown while there is no `child`.
- `semanticLabel`: What the picture shows, for a screen reader.

API: [BacklitMedia](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
