# Resizable panels: `ExpressiveResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`ExpressiveSheet.show`](side-sheet.md) for details that come and go.
- [`ExpressiveTabBar`](tabs.md) for one view at a time.

## How it is made

`ExpressiveResizable(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The pane at the end, or at the bottom.
- `Axis axis = Axis.horizontal`: Whether the panes stand side by side or below each other.
- `double? fraction`: The first pane's share of the space, from 0 to 1, when you keep it yourself.
- `double initialFraction = 0.5`: The first pane's share at first, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the first pane's new share.
- `double minFirst = 0`: The least width of the first pane, or its least height.
- `double minSecond = 0`: The least width of the second pane, or its least height.
- `FocusNode? focusNode`: The divider's focus node; null creates one.
- `bool autofocus = false`: Whether the divider takes the focus when it first appears.

Has to be true: `minFirst >= 0 && minSecond >= 0`; `initialFraction >= 0 && initialFraction <= 1`; `fraction == null || (fraction >= 0 && fraction <= 1)`.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ExpressiveResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
