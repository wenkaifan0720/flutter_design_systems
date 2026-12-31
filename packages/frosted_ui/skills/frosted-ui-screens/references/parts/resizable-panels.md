# Resizable panels: `FrostedResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`FrostedSheet.showSide`](side-sheet.md) for details that come and go.
- [`FrostedTabBar`](tabs.md) for one view at a time.

## How it is made

`FrostedResizable(…)`

- `required Widget first`: The panel before the divider.
- `required Widget second`: The panel after the divider.
- `Axis axis = Axis.horizontal`: Whether the panels are side by side or below each other.
- `double? fraction`: The share of the first panel, when your app keeps it.
- `double initialFraction = .5`: The share of the first panel at first.
- `ValueChanged<double>? onChanged`: Called with the share of the first panel when it changes.
- `double minFirst = 0`: The smallest size of the first panel.
- `double minSecond = 0`: The smallest size of the second panel.
- `FocusNode? focusNode`: The focus node of the divider; null uses its own.
- `bool autofocus = false`: Whether the divider gets the focus when it first appears.

Has to be true: `initialFraction >= 0 && initialFraction <= 1`; `fraction == null || (fraction >= 0 && fraction <= 1)`; `minFirst >= 0 && minSecond >= 0`.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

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
