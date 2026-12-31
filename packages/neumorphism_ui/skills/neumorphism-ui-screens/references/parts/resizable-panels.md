# Resizable panels: `NeumorphicResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showNeumorphicSheet`](side-sheet.md) for details that come and go.
- [`NeumorphicTabBar`](tabs.md) for one view at a time.

## How it is made

`NeumorphicResizable(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The pane at the end, or at the bottom.
- `Axis axis = Axis.horizontal`: Whether the panes are beside or below each other.
- `double initialFraction = .5`: How much of the space `first` has at the start, from 0 to 1.
- `double minFirst = 0`: The smallest width of `first` and of `second`, or their smallest heights.
- `double minSecond = 0`: The smallest width of `first` and of `second`, or their smallest heights.
- `ValueChanged<double>? onChanged`: Called with how much of the space `first` has.
- `FocusNode? focusNode`: The focus node of the knob; null creates one.
- `bool autofocus = false`: Whether the knob takes the focus when it first appears.

Has to be true: `initialFraction >= 0 && initialFraction <= 1`.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: NeumorphicResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
