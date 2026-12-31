# Resizable panels: `LacquerSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showLacquerSideSheet`](side-sheet.md) for details that come and go.
- [`LacquerTabBar`](tabs.md) for one view at a time.

## How it is made

`LacquerSplitView(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The pane at the end, or at the bottom.
- `Axis axis = Axis.horizontal`: Whether the panes are side by side or below each other.
- `double initialFraction = 0.5`: The share of the first pane at the beginning, from 0 to 1.
- `double minFirst = 120`: The least width of the first pane, or its least height.
- `double minSecond = 120`: The least width of the second pane, or its least height.
- `ValueChanged<double>? onChanged`: Called with the first pane's new share.
- `String? semanticLabel`: The name of the line for a screen reader; "Resize" in the app's language when null.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: LacquerSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
