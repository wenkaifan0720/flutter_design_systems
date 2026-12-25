# Resizable panels: `FrostedResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`FrostedSheet.showSide`](side-sheet.md) for details that come and go.
- [`FrostedTabBar`](tabs.md) for one view at a time.

## How it is made

`FrostedResizable(…)`

- `required Widget first`: The pane on the reading-start side.
- `required Widget second`: The pane beyond the divider.
- `Axis axis = Axis.horizontal`: Side by side (`Axis.horizontal`) or one over the other.
- `double? fraction`: Controls the fraction of the extent given to the first pane.
- `double initialFraction = .5`: Sets the first pane’s starting fraction when uncontrolled.
- `ValueChanged<double>? onChanged`: Receives the new split fraction.
- `double minFirst = 0`: The minimum extent of the first pane.
- `double minSecond = 0`: The minimum extent of the second pane.
- `FocusNode? focusNode`: The node that holds the divider's keyboard focus; null keeps one of its own.
- `bool autofocus = false`: Whether the divider takes keyboard focus when first shown.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: FrostedResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
