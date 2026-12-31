# Resizable panels: `CyberdeckSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showCyberdeckSideSheet`](side-sheet.md) for details that come and go.
- [`CyberdeckTabBar`](tabs.md) for one view at a time.

## How it is made

`CyberdeckSplitView(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The other pane.
- `Axis axis = Axis.horizontal`: Whether the panes are beside each other or below each other.
- `double initialFraction = 0.45`: The share of the first pane at first, from 0 to 1.
- `ValueChanged<double>? onChanged`: Called with the new share of the first pane.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: CyberdeckSplitView(
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
