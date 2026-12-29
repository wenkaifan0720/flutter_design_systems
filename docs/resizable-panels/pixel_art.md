# Resizable panels in Pixel

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/pixel_art.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/pixel_art.md) for one view at a time.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Resize the panes

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: PixelSplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane.
- `second`: The second.
- `axis`: Side by side (horizontal) or stacked.
- `initialFraction`: Its share to start.
- `fraction`: The first pane's share, when the caller keeps it.
- `minFirst`: The first pane's least extent.
- `minSecond`: The second's.
- `onChanged`: Called with the new share.
- `semanticLabel`: The seam's name, for a screen reader.

API: [PixelSplitView](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
