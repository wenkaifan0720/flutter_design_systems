# Resizable panels: `AntSplitter`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showAntDrawer`](side-sheet.md) for details that come and go.
- [`AntTabs`](tabs.md) for one view at a time.

## How it is made

`AntSplitter(…)`

- `required Widget first`: The pane before the line.
- `required Widget second`: The pane after the line.
- `Axis axis = Axis.horizontal`: Whether the panes are beside each other or one above the other.
- `double? fraction`: The share of the first pane, from 0 to 1.
- `double initialFraction = 0.5`: The share of the first pane at the start, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the new share of the first pane while the line is dragged.
- `double minFirst = 0`: The smallest width or height of the first pane.
- `double minSecond = 0`: The smallest width or height of the second pane.
- `String? semanticLabel`: The name of the line for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: AntSplitter(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
