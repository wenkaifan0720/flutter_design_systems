# Resizable panels: `SpectrumSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showSpectrumSideSheet`](side-sheet.md) for details that come and go.
- [`SpectrumTabs`](tabs.md) for one view at a time.

## How it is made

`SpectrumSplitView(…)`

- `required Widget first`: The pane at the start or at the top.
- `required Widget second`: The other pane.
- `Axis axis = Axis.horizontal`: Whether the panes are side by side or below each other.
- `double? fraction`: The share of the first pane, from 0 to 1; when null, the widget keeps it itself.
- `double initialFraction = 0.5`: The share of the first pane at the beginning, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the new share while the line is moved.
- `double minFirst = 0`: The least width or height of the first pane.
- `double minSecond = 0`: The least width or height of the second pane.
- `String? semanticLabel`: The name of the line for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: SpectrumSplitView(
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
