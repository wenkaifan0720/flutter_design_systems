# Resizable panels: `KeycapSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showKeycapSideSheet`](side-sheet.md) for details that come and go.
- [`KeycapTabBar`](tabs.md) for one view at a time.

## How it is made

`KeycapSplitView(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The other pane.
- `Axis axis = Axis.horizontal`: Whether they are side by side (`Axis.horizontal`) or one above the other.
- `double? fraction`: The share of the first pane, from 0 to 1; null keeps it inside.
- `double initialFraction = 0.4`: The share of the space that the first pane has at first, from 0 to 1.
- `ValueChanged<double>? onChanged`: Called with the new share of the first pane while the line moves.
- `double minFirst = 200`: The smallest width of the first pane, or its smallest height.
- `double minSecond = 280`: The smallest width of the second pane, or its smallest height.
- `String? semanticLabel`: The name of the line for a screen reader; null uses a text in the user's language.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: KeycapSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
