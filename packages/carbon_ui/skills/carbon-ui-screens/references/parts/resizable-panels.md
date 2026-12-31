# Resizable panels: `CarbonSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showCarbonSideSheet`](side-sheet.md) for details that come and go.
- [`CarbonTabBar`](tabs.md) for one view at a time.

## How it is made

`CarbonSplitView(…)`

- `required Widget first`: The first pane, at the start or at the top.
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: Whether the panes stand side by side or below each other.
- `double initialFraction = 0.5`: The first pane's share at first, from 0 to 1.
- `double minFirst = 120`: The least size of the first pane.
- `double minSecond = 120`: The least size of the second pane.
- `ValueChanged<double>? onChanged`: Called with the first pane's new share.
- `String? semanticLabel`: The divider's name for a screen reader; null uses a standard one.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: CarbonSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
