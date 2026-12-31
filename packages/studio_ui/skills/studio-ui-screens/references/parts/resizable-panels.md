# Resizable panels: `StudioSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showStudioSideSheet`](side-sheet.md) for details that come and go.
- [`StudioTabBar`](tabs.md) for one view at a time.

## How it is made

`StudioSplitView(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The pane at the end, or at the bottom.
- `Axis axis = Axis.horizontal`: Whether they are side by side (`Axis.horizontal`) or one above the other.
- `double initialFraction = 0.5`: The part of the space the first pane has at first, from 0 to 1.
- `double minFirst = 160`: The least width of the first pane, or its least height.
- `double minSecond = 160`: The least width of the second pane, or its least height.
- `ValueChanged<double>? onChanged`: Called with the new part of the first pane as the handle moves.
- `String? semanticLabel`: The name of the handle for a screen reader; null says "Resize the panes" in the user's language.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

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
```
