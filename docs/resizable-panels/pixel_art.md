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

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
