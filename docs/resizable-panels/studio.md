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

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
