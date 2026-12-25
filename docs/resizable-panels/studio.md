# Resizable panels in Studio

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/studio.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/studio.md) for one view at a time.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Resize the panes

```dart
import 'package:studio_ui/studio_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: StudioSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The start (or top) pane.
- `second`: The end (or bottom) pane.
- `axis`: Side by side, or stacked.
- `initialFraction`: The first pane's share at the start.
- `minFirst`: The minimum extent of the first pane.
- `minSecond`: The minimum extent of the second pane.
- `onChanged`: Called with the first pane's share as it moves.
- `semanticLabel`: What a screen reader calls the grip.

API: [StudioSplitView](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
