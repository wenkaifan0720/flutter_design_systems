# Media with fallback in Civic

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/civic.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/civic.md) for a whole part of the page that is still loading.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Resize a missing cover

```dart
import 'package:civic_ui/civic_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});
  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool wide = true;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        CivicSegmentedControl<bool>(
          labelText: 'Frame',
          segments: const [
            CivicSegment(value: true, label: 'Wide cover'),
            CivicSegment(value: false, label: 'Square cover'),
          ],
          value: wide,
          onChanged: (next) => setState(() => wide = next),
        ),
        SizedBox(
          width: 150,
          child: CivicImage(
            image: null,
            description: 'Route guide cover',
            caption: Text('Route guide'),
            aspectRatio: wide ? 16 / 9 : 1,
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: The picture; null shows its place with missingLabel.
- `description`: Says what the picture shows, for a screen reader.
- `caption`: Text under the picture.
- `aspectRatio`: The frame’s width over its height.
- `missingLabel`: Said where the picture is missing.

API: [CivicImage](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicImage-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
