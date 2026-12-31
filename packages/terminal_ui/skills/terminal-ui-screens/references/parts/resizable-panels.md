# Resizable panels: `TermSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`TermSideSheet`](side-sheet.md) for details that come and go.
- [`TermTabBar`](tabs.md) for one view at a time.

## How it is made

`TermSplitView(…)`

- `required Widget first`: What is at the start, or at the top.
- `required Widget second`: What is at the end, or at the bottom.
- `Axis axis = Axis.horizontal`: Whether they are side by side or below each other.
- `double? fraction`: The share of `first`, if you keep it yourself; null leaves that to the view.
- `double initialFraction = 0.5`: The share of `first` that it begins with, for a view without `fraction`.
- `ValueChanged<double>? onChanged`: Called with the new share of `first`.
- `double minFirst = 0`: The least size of `first`, in logical pixels.
- `double minSecond = 0`: The least size of `second`, in logical pixels.
- `String? semanticLabel`: The name of the line for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: TermSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
