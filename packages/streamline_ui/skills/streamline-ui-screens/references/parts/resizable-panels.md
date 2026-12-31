# Resizable panels: `StreamlineSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showStreamlineSideSheet`](side-sheet.md) for details that come and go.
- [`StreamlineTabBar`](tabs.md) for one view at a time.

## How it is made

`StreamlineSplitView(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The pane at the end, or at the bottom.
- `Axis axis = Axis.horizontal`: Whether they are side by side (`Axis.horizontal`) or one above the other.
- `double? fraction`: The part of the space the first pane has, from 0 to 1; null keeps it inside.
- `double initialFraction = 0.5`: How much of the space the first pane has at first, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the new part as the handle moves.
- `double minFirst = 0`: The least width of the first pane, or its least height.
- `double minSecond = 0`: The least width of the second pane, or its least height.
- `String? semanticLabel`: The name of the handle for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: StreamlineSplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
