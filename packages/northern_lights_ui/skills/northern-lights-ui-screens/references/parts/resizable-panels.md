# Resizable panels: `AuroraSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showAuroraSideSheet`](side-sheet.md) for details that come and go.
- [`AuroraTabBar`](tabs.md) for one view at a time.

## How it is made

`AuroraSplitView(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The other pane.
- `Axis axis = Axis.horizontal`: Whether the panes are beside each other or below each other.
- `double? fraction`: The share of the first pane, from 0 to 1; null lets it keep its own state.
- `double initialFraction = 0.5`: The share of the first pane at first, if you don't give `fraction`.
- `ValueChanged<double>? onChanged`: Called with the new share.
- `double minFirst = 0`: The smallest size of the first pane.
- `double minSecond = 0`: The smallest size of the second pane.
- `String? semanticLabel`: The name of the line for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: AuroraSplitView(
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
