# Resizable panels: `BrutalSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showBrutalSideSheet`](side-sheet.md) for details that come and go.
- [`BrutalTabBar`](tabs.md) for one view at a time.

## How it is made

`BrutalSplitView(…)`

- `required Widget first`: The first area: at the start, or at the top.
- `required Widget second`: The second area.
- `Axis axis = Axis.horizontal`: Whether the areas are beside each other or one below the other.
- `double initialFraction = 0.5`: The share of the first area at the start, 0 to 1.
- `double minFirst = 120`: The least size of the first area.
- `double minSecond = 120`: The least size of the second area.
- `ValueChanged<double>? onChanged`: Called with the share of the first area while it changes.
- `String? semanticLabel`: The name of the line for a screen reader; null uses "Resize" in the user's language.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: BrutalSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
