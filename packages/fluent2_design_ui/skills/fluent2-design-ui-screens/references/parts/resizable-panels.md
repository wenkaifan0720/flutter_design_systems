# Resizable panels: `Fluent2Resizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`Fluent2Sheet`](side-sheet.md) for details that come and go.
- [`Fluent2TabList`](tabs.md) for one view at a time.

## How it is made

`Fluent2Resizable(…)`

- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required Widget first`: The area at the start or the top.
- `required Widget second`: The area at the end or the bottom.
- `Axis axis = Axis.horizontal`: Whether they are side by side or one below the other.
- `double initialFraction = .5`: The part of the space that `first` has at the beginning, from 0 to 1.
- `double minFirst = 0`: The least width or height of `first`.
- `double minSecond = 0`: The least width or height of `second`.
- `ValueChanged<double>? onChanged`: Called with the new part of `first`, from 0 to 1, while it changes.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: Fluent2Resizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
