# Media with fallback in Terminal

Media with fallback keeps the place of a picture, and fills it when the picture is missing.

**Use it** for covers and photos that may load late or not at all.

**Use instead:**

- [Avatar](https://wenkaifan0720.github.io/flutter_design_systems/docs/avatar/terminal.md) for a person.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/terminal.md) for a whole part of the page that is still loading.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Resize a missing cover

Terminal measures a picture in text lines. The example rounds the requested cover height to the nearest line.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          LayoutBuilder(
            builder: (context, room) {
              final line = context.termGrid.lineHeight;
              final width = room.maxWidth.clamp(0.0, 156.0);
              final rows = (width / (square ? 1.0 : 16 / 9) / line).round();
              return SizedBox(
                width: width,
                child: TermMedia(
                  alt: 'Route guide cover',
                  lines: rows.clamp(1, 20),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(square ? 'Wide cover' : 'Square cover'),
            onPressed: () => setState(() => square = !square),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ResizeCover()),
  ),
);
```

## Parameters

- `image`: The picture, such as an AssetImage or a NetworkImage; null shows the shade.
- `alt`: Describes the image to a screen reader.
- `lines`: The height in terminal text lines.
- `fit`: Controls how the image fills the available space.

API: [TermMedia](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermMedia-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Square cover or Wide cover and activate it to change the frame.
- **Screen readers.** Read the missing cover’s description and the resize action. The description stays the same when the shape changes.
- **Direction and type.** The empty picture keeps its proportions in either direction. Its label and the resize action use the selected text size.
